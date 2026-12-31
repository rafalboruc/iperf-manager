Name:           iperf-manager
Version:        1.3.1
Release:        1%{?dist}
Summary:        LAN bandwidth testing desktop application
License:        MIT
URL:            https://github.com/rafalboruc/iperf-manager
Source0:        %{name}-%{version}.tar.gz
BuildArch:      noarch

Requires:       python3
Requires:       python3-flask
Requires:       python3-flask-socketio
Requires:       python3-croniter
Requires:       python3-matplotlib
Requires:       iperf3
Requires:       firefox

%description
iperf-manager is a desktop application for discovering LAN agents and
running interactive iperf3 bandwidth tests between computers. The dashboard
and this computer's agent run only while the desktop application is open.

%prep
%autosetup -n %{name}-%{version}

%build
# The React frontend is built locally by packaging/build-rpm.sh before the
# source archive is assembled. RPM builds do not run tests or fetch npm deps.

%install
install -d %{buildroot}%{_libexecdir}/iperf-manager
install -d %{buildroot}%{_bindir}
install -d %{buildroot}%{_datadir}/applications
install -d %{buildroot}%{_datadir}/icons/hicolor/512x512/apps

cp -a main_agent.py main_web.py core web %{buildroot}%{_libexecdir}/iperf-manager/
rm -rf %{buildroot}%{_libexecdir}/iperf-manager/web/frontend
install -d %{buildroot}%{_libexecdir}/iperf-manager/web/frontend
test -s web/frontend/dist/index.html
cp -a web/frontend/dist %{buildroot}%{_libexecdir}/iperf-manager/web/frontend/

install -m 0755 launch-iperf-manager %{buildroot}%{_libexecdir}/iperf-manager/launch-iperf-manager
install -m 0755 packaging/iperf-manager-wrapper %{buildroot}%{_bindir}/iperf-manager
install -m 0644 packaging/iperf-manager.desktop %{buildroot}%{_datadir}/applications/iperf-manager.desktop
install -m 0644 assets/iperf-manager.png %{buildroot}%{_datadir}/icons/hicolor/512x512/apps/iperf-manager.png

%files
%license LICENSE
%doc README.md
%{_bindir}/iperf-manager
%{_libexecdir}/iperf-manager/
%{_datadir}/applications/iperf-manager.desktop
%{_datadir}/icons/hicolor/512x512/apps/iperf-manager.png
