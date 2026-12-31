# Fedora RPM

The RPM is built on a Fedora machine from the checked-out Git revision. The
React frontend is built locally first and included in the RPM; npm is not
needed on computers that install the finished package.

## Build on Fedora

Install the local build tools once:

```bash
sudo dnf install -y rpm-build desktop-file-utils
```

Node.js and npm must also be installed on the build computer.

From the repository checkout:

```bash
bash packaging/build-rpm.sh
```

The script runs `npm ci`, builds the frontend, validates the desktop entry,
creates a source archive containing the built frontend, and runs `rpmbuild`
locally. It does not run the project's test suite.

Output:

- `~/rpmbuild/RPMS/noarch/iperf-manager-1.3.1-1.fc45.noarch.rpm`
- `~/rpmbuild/RPMS/noarch/iperf-manager-latest.noarch.rpm`

## Install from a GitHub Release

After the versioned RPM and `iperf-manager-latest.noarch.rpm` have been
uploaded to the GitHub Release:

```bash
sudo dnf install -y https://github.com/rafalboruc/iperf-manager/releases/latest/download/iperf-manager-latest.noarch.rpm
```

The RPM installs the desktop launcher, application icon, Python runtime
dependencies and iperf3. It does not create system services, enable autostart,
or start background processes. The local agent and dashboard are started by
the desktop launcher and stopped when the application session ends.

Application reports and profiles are stored in the user's
`~/.local/share/iperf-manager` directory. Session state and logs are stored
under `~/.local/state/iperf-manager`.
