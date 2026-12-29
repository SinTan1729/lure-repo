#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sayantan Santra <mail@sayantansantra.com>
# SPDX-License-Identifier: GPL-3.0-only

# This is a script to update checksums for sources in lure build scripts
# This is a crude analog for updpkgsums for PKGBUILD files
# The script assumed that matching sources* and checksums* lines are already there
# --force will always update the checksums

import hashlib
import os
import platform
import sys
import tempfile
import time
from datetime import UTC, datetime
from email.utils import parsedate_to_datetime
from pathlib import Path
from urllib.parse import urlparse

import requests

# Global variables
force: bool = False
name: str | None = None
old_version: str | None = None
git_repo: str | None = None
skip_updates: bool = False
architectures: list[str] = []
sources: dict[str, list[str]] = {}
checksums: dict[str, list[str]] = {}
sys_arch: str | None = None


class RetryBudget:
    def __init__(
        self,
        timeout: float = 120,
        initial_delay: float = 1,
        max_delay: float = 30,
    ):
        self.deadline = time.monotonic() + timeout
        self.initial_delay = initial_delay
        self.max_delay = max_delay

    def remaining(self) -> float:
        return max(0, self.deadline - time.monotonic())

    def retry_after(self, response: requests.Response) -> float | None:
        value = response.headers.get('Retry-After')
        if value is None:
            return None

        try:
            return max(0, float(value))
        except ValueError:
            try:
                date = parsedate_to_datetime(value)
                if date.tzinfo is None:
                    date = date.replace(tzinfo=UTC)
                return max(0, (date - datetime.now(UTC)).total_seconds())
            except (TypeError, ValueError, OverflowError):
                return None

    def run(self, operation, description: str):
        attempt = 0

        while True:
            remaining = self.remaining()
            if remaining <= 0:
                raise TimeoutError(f'Retry budget exhausted while {description}.')

            try:
                return operation(remaining)

            except requests.RequestException as exc:
                response = exc.response

                # Only retry transient HTTP errors and network failures.
                if response is not None and response.status_code not in {429, 500, 502, 503, 504}:
                    raise

                delay = min(
                    self.initial_delay * (2**attempt),
                    self.max_delay,
                )

                if response is not None:
                    retry_after = self.retry_after(response)
                    if retry_after is not None:
                        delay = max(delay, retry_after)

                remaining = self.remaining()

                if delay >= remaining:
                    raise TimeoutError(f'Retry budget exhausted while {description}.') from exc

                attempt += 1
                print(
                    f'Request failed while {description}: {exc}. '
                    f'Retrying in {delay:.1f}s '
                    f'(attempt {attempt}, '
                    f'{remaining - delay:.1f}s budget remaining).'
                )

                time.sleep(delay)


def unquote(s: str) -> str:
    if s.startswith("'") and s.endswith("'"):
        s = s[1:-1]
    if s.startswith('"') and s.endswith('"'):
        s = s[1:-1]
    return s


def expand_vars(s: str, source: str, version: str) -> str:
    if name is not None:
        s = s.replace('${name}', name)
    if version is not None:
        s = s.replace('${version}', version)
    if git_repo is not None:
        s = s.replace('${git_repo}', git_repo)
    if source == 'any' and sys_arch is not None:
        source = sys_arch
    s = s.replace('${ARCH}', source)

    if '${' in s:
        raise IndexError(f'Unable to expand all vars in: {s}')
    return s


def read_args(args):
    global force, sys_arch
    if '--force' in args:
        force = True

    sys_arch = platform.machine().lower()
    if sys_arch == 'x86_64':
        sys_arch = 'amd64'


def read_vars():
    global name, old_version, git_repo, sources, checksums, skip_updates
    sources, checksums = {}, {}
    with open('lure.sh') as f:
        while line := f.readline():
            line = line.rstrip('\n').strip()
            if '=' not in line:
                continue

            var, val = line.split('=', 1)
            match var:
                case 'name':
                    name = unquote(val)
                case 'version':
                    old_version = unquote(val)
                case 'git_repo':
                    git_repo = unquote(val)
                    continue
                case 'updater_script_skip':
                    skip_updates = unquote(val) == 'true'
                case 'architectures':
                    for item in val.strip()[1:-1].split("'"):
                        if item.strip():
                            architectures.append(item)

            if not var.startswith(('sources', 'checksums')):
                continue

            try:
                entry, arch = var.split('_', 1)
            except ValueError:
                entry, arch = var, 'any'
            values: list[str] = []
            if ')' in line:
                values.append(unquote(line.split('(', 1)[1].rstrip(')')))
            else:
                while True:
                    line = f.readline()
                    if line.startswith(')'):
                        break
                    values.append(unquote(line.rstrip('\n').strip()))

            if entry == 'sources':
                sources[arch] = values
            elif entry == 'checksums':
                checksums[arch] = values


def get_github_token() -> str | None:
    if token := os.environ.get('GITHUB_TOKEN', '').strip():
        print('Using GitHub token from workflow env.')
        return token

    config_dir = Path(os.environ.get('XDG_CONFIG_HOME', '~/.config')).expanduser()
    token_file = config_dir / 'github_token'

    try:
        token = token_file.read_text().strip()
        if token:
            print('Using GitHub token from config file.')
            return token
    except FileNotFoundError:
        pass

    return None


github_token = get_github_token()


def safe_get(
    ses: requests.Session,
    url: str,
    budget: RetryBudget,
) -> dict:
    def operation(remaining):
        headers = {}
        if urlparse(url).hostname == 'api.github.com' and (token := github_token):
            headers['Authorization'] = f'Bearer {token}'
            headers['X-GitHub-Api-Version'] = '2026-03-10'
        req = ses.get(
            url,
            headers=headers,
            timeout=(min(3, remaining), min(10, remaining)),
        )
        req.raise_for_status()
        return req.json()

    return budget.run(operation, f'fetching {url}')


def get_latest_version(
    ses: requests.Session,
    budget: RetryBudget,
) -> str:
    if git_repo is None:
        sys.exit('Unable to get latest version. No github repo provided!')
    vers: str | None = safe_get(
        ses, f'https://api.github.com/repos/{git_repo}/releases/latest', budget
    ).get('tag_name')
    if vers is not None and vers.startswith('v'):
        vers = vers[1:]
    if vers is None:
        sys.exit('Unable to get latest version. No github repo provided!')
    return vers


def get_source_checksum(
    ses: requests.Session,
    url: str,
    source: str,
    version: str,
    budget: RetryBudget,
) -> str:
    url = expand_vars(url, source, version)
    parsed = urlparse(url)
    parts = parsed.path.removeprefix('/').split('/')
    if (
        parsed.netloc in {'github.com', 'www.github.com'}
        and len(parts) == 6
        and parts[2:4] == ['releases', 'download']
    ):
        owner, repo, _, _, tag, filename = parts
        res = safe_get(
            ses, f'https://api.github.com/repos/{owner}/{repo}/releases/tags/{tag}', budget
        )
        try:
            asset: dict = next(filter(lambda f: f['name'] == filename, res['assets']))
            return asset['digest'].split('sha256:', 1)[1]
        except (KeyError, IndexError, StopIteration):
            print('Unable to find digest through GitHub API. Will try to download...')

    def download(remaining):
        r = ses.get(
            url,
            stream=True,
            timeout=(min(3, remaining), min(10, remaining)),
        )
        r.raise_for_status()

        sha256 = hashlib.sha256()
        try:
            for chunk in r.iter_content(chunk_size=8192):
                if time.monotonic() >= budget.deadline:
                    raise TimeoutError('Package retry budget exhausted.')

                if chunk:
                    sha256.update(chunk)
        finally:
            r.close()

        return sha256.hexdigest()

    return budget.run(download, f'downloading {url}')


def write_file(target_version):
    with tempfile.NamedTemporaryFile('w', delete=False, dir='.') as out, open('lure.sh') as f:
        while line := f.readline():
            if line.startswith('version='):
                out.write(f'version={target_version}\n')
            elif line.startswith('checksums'):
                prefix = line.split('=', 1)[0]
                try:
                    arch = prefix.split('_', 1)[1]
                    suffix = '_' + arch
                except IndexError:
                    arch = 'any'
                    suffix = ''
                if len(checksums[arch]) == 1:
                    out.write(f"checksums{suffix}=('{checksums[arch][0]}')\n")
                else:
                    out.write(f'checksums{suffix}=(\n')
                    for checksum in checksums[arch]:
                        out.write(f"    '{checksum}'\n")
                    out.write(')\n')
                    while not line.startswith(')'):
                        line = f.readline()
            else:
                out.write(line)
    os.replace(out.name, 'lure.sh')


def main(args: list[str]):
    read_args(args)
    read_vars()

    if name is None:
        raise ValueError('No name found!')
    print(f'Processing {name}...')
    if old_version is None:
        raise ValueError('No version found!')
    print(f'Detected version: {old_version}')
    if skip_updates:
        print('Skipping update due to config.')
        sys.exit()
    if [len(sources[k]) for k in sources] != [
        len(checksums[k]) for k in checksums
    ] or sources.keys() != checksums.keys():
        raise ValueError('Sources and checksums are not one-to-one!')
    if not sources:
        print('No sources to update.')
        sys.exit()
    if len(set(architectures)) != len(architectures):
        raise ValueError('Repeated value in architectures!')
    if set(architectures) != set(sources.keys()) and not (
        len(sources) == 1 and len(architectures) == 1 and next(iter(sources)) == 'any'
    ):
        raise ValueError('Sources and architectures are not one-to-one!')

    session = requests.session()
    budget = RetryBudget(timeout=120)
    target_version = get_latest_version(session, budget)

    if old_version == target_version and not force:
        print('Package is up-to-date.')
        sys.exit()

    if not force:
        print('Update available.')
        print(f'{name}: {old_version} -> {target_version}')
    print('Updating checksums for the following architectures:', ', '.join(architectures))

    for key, source in sources.items():
        for i, item in enumerate(source):
            if checksums[key][i] == 'SKIP':
                continue
            checksum = get_source_checksum(session, item, key, target_version, budget)
            checksums[key][i] = checksum

    write_file(target_version)
    print('Updated package.')


if __name__ == '__main__':
    main(sys.argv)
