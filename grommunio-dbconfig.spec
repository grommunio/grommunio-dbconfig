#
# spec file for package dbconfig-common
#
# Copyright (c) 2026 SUSE LLC
#
# All modifications and additions to the file contributed by third parties
# remain the property of their copyright owners, unless otherwise agreed
# upon. The license for this file, and modifications and additions to the
# file, is the same license as for the pristine package itself (unless the
# license for the pristine package is not an Open Source License, in which
# case the license is the MIT License). An "Open Source License" is a
# license that conforms to the Open Source Definition (Version 1.9)
# published by the Open Source Initiative.

# Please submit bugfixes or comments via https://bugs.opensuse.org/
#


Name:           grommunio-dbconfig
Version:        2.0.25
Release:        1.1
Summary:	Debian DB config using debconf port to OpenSuse  and RPM distros
Group:		System/Management

License:        GPL-2.0-or-later
URL:            https://salsa.debian.org/debian/dbconfig-common
Source:         %{name}-%{version}.tar.xz

BuildArch:	noarch
BuildRequires:  bash
BuildRequires:  fdupes
BuildRequires:  po-debconf
BuildRequires:  sed
Requires:	grommunio-debconf
Requires:	grommunio-pkg-bits
# FAr better looking dialogs, no terminal type issues cf dialog program
Requires:	(newt or dialog)
Provides:	dbconfig-common

%description
Core dbconfig-common library. Ported to RPM for usage in grommunio packagin and set up scripts.
Required by other dbconfig-<mysql|pgsql|sqlite> packages.

%package mysql
Summary: Grommunio dbconfig mysql package for mysql DB configuration
Requires: %{name} = %{version}-%{release}
Provides: dbconfig-mysql

%description mysql
Set up MySQL or MariaDB via grommunio-dbconfig

%package pgsql
Summary: Grommunio dbconfig pgsql package for PostgresQL DB configuration
Requires: %{name} = %{version}-%{release}
Provides: dbconfig-pgsql

%description pgsql
Set up PostgresQL via grommunio-dbconfig

%package sqlite
Summary: Grommunio dbconfig sqlite package for SQLite DB configuration
Requires: %{name} = %{version}-%{release}
Provides: dbconfig-sqlite

%description sqlite
Set up PostgresQL via grommunio-dbconfig

%package no-thanks
Summary: Grommunio dbconfig no-thanks  package for No DB configuration
Requires: %{name} = %{version}-%{release}
Provides: dbconfig-no-thanks

%description no-thanks
Depend on this to not configure DB using grommunio dbconfig

%prep
%setup -q

%build

%install
install -d %{buildroot}/etc/dbconfig-common
install -m 644 -D debian/dbconfig-common.logrotate %{buildroot}/etc/logrotate.d/grommunio-dbconfig
install -d %{buildroot}/usr/sbin
install -m 755 dbconfig-generate-include %{buildroot}/usr/sbin
install -m 755 dbconfig-load-include %{buildroot}/usr/sbin
install -d %{buildroot}/usr/share/grommunio-pkg-bits/scripts
install -m 755 setup-grommunio-dbconfig %{buildroot}/usr/share/grommunio-pkg-bits/scripts
# The following is full of package name 'traps'
#ln -s setup-grommunio-dbconfig %{buildroot}/usr/share/grommunio-pkg-bits/scripts/clean-dbconfig-db
install -d %{buildroot}/usr/share/dbconfig-common/internal
install -d %{buildroot}/usr/share/dbconfig-common/data
cp -pr dpkg %{buildroot}/usr/share/dbconfig-common
cp -pr internal/common %{buildroot}/usr/share/dbconfig-common/internal
cp -pr internal/mysql %{buildroot}/usr/share/dbconfig-common/internal
ln -s mysql %{buildroot}/usr/share/dbconfig-common/internal/dbc-mysql
cp -pr internal/pgsql %{buildroot}/usr/share/dbconfig-common/internal
ln -s pgsql %{buildroot}/usr/share/dbconfig-common/internal/dbc-pgsql
cp -pr internal/sqlite %{buildroot}/usr/share/dbconfig-common/internal
ln -s sqlite %{buildroot}/usr/share/dbconfig-common/internal/dbc-sqlite
cp -pr internal/dbc-no-thanks %{buildroot}/usr/share/dbconfig-common/internal
install -d %{buildroot}/usr/share/man/man1
gzip -c < dbconfig-generate-include.1 > %{buildroot}/usr/share/man/man1/dbconfig-generate-include.1.gz
gzip -c < dbconfig-load-include.1 > %{buildroot}/usr/share/man/man1/dbconfig-load-include.1.gz
install -d %{buildroot}/var/cache/dbconfig-common/backups
install -d %{buildroot}/var/log/dbconfig-common
install -d %{buildroot}/var/lib/dpkg/info
install -m 0755 debian/dbconfig-common.config %{buildroot}/var/lib/dpkg/info
po2debconf debian/dbconfig-common.templates > %{buildroot}/var/lib/dpkg/info/dbconfig-common.templates
sed -i '/./,$!d' %{buildroot}/var/lib/dpkg/info/dbconfig-common.templates
install -d %{buildroot}/usr/share/doc/packages/grommunio-dbconfig
cp -pr examples %{buildroot}/usr/share/doc/packages/grommunio-dbconfig
%fdupes %{buildroot}/usr/share/doc/packages/grommunio-dbconfig/examples
install -d %{buildroot}/usr/share/doc/packages/dbconfig-mysql
install -d %{buildroot}/usr/share/doc/packages/dbconfig-pgsql
install -d %{buildroot}/usr/share/doc/packages/dbconfig-sqlite
install -d %{buildroot}/usr/share/doc/packages/dbconfig-no-thanks

%files
%license debian/copyright AFL GPL COPYING
%doc README.pgsql TODO THANKS 
%dir %_sysconfdir/dbconfig-common 
%config(noreplace) %_sysconfdir/logrotate.d/grommunio-dbconfig
%_sbindir/dbconfig-*
%_mandir/man1/*.[0-9]*
%dir %{_usr}/share/grommunio-pkg-bits
%dir %{_usr}/share/grommunio-pkg-bits/scripts
%_usr/share/grommunio-pkg-bits/scripts/setup-grommunio-dbconfig
#%_usr/share/grommunio-pkg-bits/scripts/clean-dbconfig-db
%_datadir/dbconfig-common/
%_usr/share/doc/packages/grommunio-dbconfig/examples/
%_var/cache/dbconfig-common
%_var/log/dbconfig-common
%_var/lib/dpkg
%exclude %_datadir/dbconfig-common/internal/dbc-mysql
%exclude %_datadir/dbconfig-common/internal/dbc-pgsql
%exclude %_datadir/dbconfig-common/internal/dbc-sqlite
%exclude %_datadir/dbconfig-common/internal/dbc-no-thanks

%files mysql
%license debian/copyright AFL GPL COPYING
%doc TODO THANKS 
%_datadir/dbconfig-common/internal/dbc-mysql

%files pgsql
%license debian/copyright AFL GPL COPYING
%doc README.pgsql TODO THANKS 
%_datadir/dbconfig-common/internal/dbc-pgsql

%files sqlite
%license debian/copyright AFL GPL COPYING
%doc TODO THANKS 
%_datadir/dbconfig-common/internal/dbc-sqlite

%files no-thanks
%license debian/copyright AFL GPL COPYING
%doc TODO THANKS 
%_datadir/dbconfig-common/internal/dbc-no-thanks

%pre
if test $1 -eq 1; then
	# rather sensitive data can go here, so let's create the logfile
	# ahead of time with safer permissions.
	if [ ! -d /var/log/dbconfig-common ]; then
        	mkdir /var/log/dbconfig-common
        	touch /var/log/dbconfig-common/dbc.log
        	chmod 600 /var/log/dbconfig-common/dbc.log
	fi
fi

%post
if test -e /usr/share/grommunio-pkg-bits/scripts/setup-include.sh; then
	if test -x /usr/share/grommunio-pkg-bits/scripts/setup-grommunio-dbconfig; then
		DEBIAN_FRONTEND=noninteractive /usr/share/grommunio-pkg-bits/scripts/setup-grommunio-dbconfig configure
	fi
fi

%postun
if test $1 -eq 0; then
	# only do this on uninstall
	if test -x /usr/share/grommunio-pkg-bits/scripts/clean-debconf-db; then
		/usr/share/grommunio-pkg-bits/scripts/clean-debconf-db dbconfig-common
	fi
	# Clean out /var/log/dbconfig-common
	rm -rf /var/log/dbconfig-common || :
fi

%changelog
* Tue Mar 24 2026 Matthew Grant <matt.grant@gommunio.com> - 1:2.0.25-1 -
  1st port to Open Suse and RPM distros for use with grommunio
