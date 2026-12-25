# GENERATED L-009 hermetic Python build (--network=none, SBOM+SLSA-attestation-producing).
# Pinned base from BASE_IMAGE_DIGESTS.lock; vendored wheelhouse + source + debs from Dockerfile.vendor.
# pydeps sub-stage installs the wheelhouse offline; COPY /deps /usr/local keeps pip OUT of the runtime SBOM.
# CPython 3.12.16 COMPILED HERE, offline, from python.org's tarball (sha256 re-checked) and the vendored
# build debs, by the same command the vendor stage ran; linked against Ubuntu's libraries (debs the scan
# sees, apt fixes). The runtime takes /usr/local from this stage and none of the toolchain.
FROM ubuntu:24.04@sha256:71ce974fca8456629225ce15108a7d8907a5a24da3afc1d45936d043dbf0d8eb AS cpython
ARG SOURCE_DATE_EPOCH=1798178598
ENV SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH}
COPY vendored/python/debs/ /tmp/cpython-debs/
COPY vendored/python/Python-3.12.16.tar.xz /tmp/Python-3.12.16.tar.xz
RUN set --; for f in /tmp/cpython-debs/*.deb; do [ -e "$f" ] && set -- "$@" "$f"; done; \
    for pass in 1 2 3 4 5; do [ $# -eq 0 ] || dpkg -i --skip-same-version "$@" >/dev/null 2>&1 && break; done; \
    dpkg --configure -a && bad= && for d in "$@"; do p=$(dpkg-deb -f "$d" Package) v=$(dpkg-deb -f "$d" Version); \
      case "$(dpkg-query -W -f='${Version} ${db:Status-Abbrev}' "$p" 2>/dev/null)" in "$v ii"*) ;; *) bad="$bad $p=$v" ;; esac; done && \
    { [ -z "$bad" ] || { echo "vendored debs not installed at their vendored version:$bad" >&2; false; }; } && \
    : "${SOURCE_DATE_EPOCH:?the CPython build needs SOURCE_DATE_EPOCH}" && \
    echo "b5796915dc45ff745cfb4e990a7e7c93d6f546328a102ce31448d69ebc37575c  /tmp/Python-3.12.16.tar.xz" | sha256sum -c - && \
    mkdir -p /usr/src/python && tar -xJf /tmp/Python-3.12.16.tar.xz -C /usr/src/python --strip-components=1 --no-same-owner && \
    rm -rf /tmp/cpython-debs /tmp/Python-3.12.16.tar.xz && cd /usr/src/python && \
    export DEB_BUILD_MAINT_OPTIONS=optimize=-lto && \
    PYCF="$(dpkg-buildflags --get CFLAGS) $(dpkg-buildflags --get CPPFLAGS)" && PYLD="$(dpkg-buildflags --get LDFLAGS)" && \
    ./configure --build=x86_64-linux-gnu --prefix=/usr/local --enable-shared --enable-loadable-sqlite-extensions --enable-option-checking=fatal --disable-test-modules --without-static-libpython --with-ensurepip=install --with-system-expat --without-system-libmpdec --with-dbmliborder= py_cv_module__dbm=n/a py_cv_module__gdbm=n/a py_cv_module__tkinter=n/a && \
    make -j"$(nproc)" "EXTRA_CFLAGS=$PYCF" "LDFLAGS=$PYLD,--strip-all" && \
    rm python && make -j"$(nproc)" "EXTRA_CFLAGS=$PYCF" "LDFLAGS=$PYLD,--strip-all,-rpath='\$\$ORIGIN/../lib'" python && \
    make install COMPILEALL_OPTS=--invalidation-mode=checked-hash && \
    cd / && rm -rf /usr/src/python /usr/local/lib/python3.12/idlelib /usr/local/lib/python3.12/tkinter /usr/local/lib/python3.12/turtledemo /usr/local/bin/idle3* && \
    for s in pip3 pydoc3 python3 python3-config; do ln -sfT "$s" "/usr/local/bin/${s%3*}${s#*3}"; done && \
    ldconfig && /usr/local/bin/python3 -I -B -c "import ssl, sqlite3, zlib, bz2, lzma, ctypes, uuid, pyexpat, decimal, readline, curses, hashlib, sys, importlib.util as u; bad = [m for m in ('_dbm', '_gdbm', '_tkinter') if u.find_spec(m)]; assert not bad, ('built but must not be', bad); print(sys.version.replace(chr(10), ' '), '|', ssl.OPENSSL_VERSION, '| sqlite', sqlite3.sqlite_version, '| expat', pyexpat.EXPAT_VERSION)" && \
    ldd /usr/local/lib/python3.12/lib-dynload/_ssl.cpython-*.so | grep -qE 'libssl.so.3 => /(usr/)?lib/x86_64-linux-gnu/' && ldd /usr/local/lib/python3.12/lib-dynload/_sqlite3.cpython-*.so | grep -qE 'libsqlite3.so.0 => /(usr/)?lib/x86_64-linux-gnu/' && ldd /usr/local/lib/python3.12/lib-dynload/pyexpat.cpython-*.so | grep -qE 'libexpat.so.1 => /(usr/)?lib/x86_64-linux-gnu/' && ldd /usr/local/lib/python3.12/lib-dynload/_ctypes.cpython-*.so | grep -qE 'libffi.so.8 => /(usr/)?lib/x86_64-linux-gnu/' && ldd /usr/local/lib/python3.12/lib-dynload/_lzma.cpython-*.so | grep -qE 'liblzma.so.5 => /(usr/)?lib/x86_64-linux-gnu/' && ldd /usr/local/lib/python3.12/lib-dynload/_bz2.cpython-*.so | grep -qE 'libbz2.so.1.0 => /(usr/)?lib/x86_64-linux-gnu/' && ldd /usr/local/lib/python3.12/lib-dynload/_uuid.cpython-*.so | grep -qE 'libuuid.so.1 => /(usr/)?lib/x86_64-linux-gnu/' && ldd /usr/local/lib/python3.12/lib-dynload/zlib.cpython-*.so | grep -qE 'libz.so.1 => /(usr/)?lib/x86_64-linux-gnu/'
FROM cpython AS pydeps
ENV PIP_DISABLE_PIP_VERSION_CHECK=1
COPY vendored/wheelhouse /wheelhouse
RUN pip install --no-index --no-cache-dir --no-compile --find-links=/wheelhouse -c /wheelhouse/constraints.txt -r /wheelhouse/requirements.lock --target=/deps
FROM ubuntu:24.04@sha256:71ce974fca8456629225ce15108a7d8907a5a24da3afc1d45936d043dbf0d8eb AS nativebuild
ENV DEBIAN_FRONTEND=noninteractive
RUN --mount=type=bind,source=vendored/debs,target=/tmp/debs --mount=type=bind,source=vendored/native-debs,target=/tmp/ndebs \
    set --; for f in /tmp/debs/*.deb /tmp/ndebs/*.deb; do [ -e "$f" ] && set -- "$@" "$f"; done; \
    for pass in 1 2 3 4 5; do [ $# -eq 0 ] || dpkg -i --skip-same-version "$@" >/dev/null 2>&1 && break; done; \
    dpkg --configure -a && bad= && for d in "$@"; do p=$(dpkg-deb -f "$d" Package) v=$(dpkg-deb -f "$d" Version); \
      case "$(dpkg-query -W -f='${Version} ${db:Status-Abbrev}' "$p" 2>/dev/null)" in "$v ii"*) ;; *) bad="$bad $p=$v" ;; esac; done && \
    { [ -z "$bad" ] || { echo "vendored debs not installed at their vendored version:$bad" >&2; false; }; }
ARG SOURCE_DATE_EPOCH=1798178598
ENV SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH}
COPY vendored/native-downloads/ /native/downloads/
WORKDIR /native
RUN cd /native/downloads && printf '%s\n' '2565b5c837050e958f70fb0f73c48e2bca4542ad349fd356f46fb0c72610bc6e  nginx-1.30.7.tar.gz' '800eba641c29b89dfd00a97ccac314a2b7768bdd85ea37ed819452494a5633cd  headers-more-nginx-module-0.41.tar.gz' '4be0ea0488e32de260058462a44a040f0542cd26a9fb6fa6d2514f9dd8ec1609  fail2ban-1.1.1.tar.gz' | sha256sum -c -
RUN tar -xzf downloads/nginx-1.30.7.tar.gz && tar -xzf downloads/headers-more-nginx-module-0.41.tar.gz && cd nginx-1.30.7 && ./configure --prefix=/opt/nginx --sbin-path=/opt/nginx/sbin/nginx --conf-path=/etc/nginx/nginx.conf --modules-path=/opt/nginx/modules --error-log-path=/dev/stderr --http-log-path=/dev/stdout --pid-path=/run/swag/nginx.pid --lock-path=/run/swag/nginx.lock --http-client-body-temp-path=/tmp/nginx/client_body --http-proxy-temp-path=/tmp/nginx/proxy --http-fastcgi-temp-path=/tmp/nginx/fastcgi --http-uwsgi-temp-path=/tmp/nginx/uwsgi --http-scgi-temp-path=/tmp/nginx/scgi --with-threads --with-file-aio --with-pcre-jit --with-http_ssl_module --with-http_v2_module --with-http_v3_module --with-http_realip_module --with-http_addition_module --with-http_sub_module --with-http_dav_module --with-http_gunzip_module --with-http_gzip_static_module --with-http_auth_request_module --with-http_secure_link_module --with-http_slice_module --with-http_stub_status_module --with-stream --with-stream_ssl_module --with-stream_ssl_preread_module --with-stream_realip_module --with-mail --with-mail_ssl_module --add-module=../headers-more-nginx-module-0.41 --with-cc-opt='-O2 -fstack-protector-strong -D_FORTIFY_SOURCE=2 -ffile-prefix-map=/native=.' --with-ld-opt='-Wl,-z,relro,-z,now' && make -j"$(nproc)" && make install && strip /opt/nginx/sbin/nginx && /opt/nginx/sbin/nginx -V
RUN tar -xzf downloads/fail2ban-1.1.1.tar.gz && mv fail2ban-1.1.1 /opt/fail2ban && rm -rf /opt/fail2ban/fail2ban/tests /opt/fail2ban/.github && cp -R /opt/fail2ban/config /etc/fail2ban && sed -i 's/#allowipv6 = auto/allowipv6 = auto/' /etc/fail2ban/fail2ban.conf
FROM ubuntu:24.04@sha256:71ce974fca8456629225ce15108a7d8907a5a24da3afc1d45936d043dbf0d8eb
ENV DEBIAN_FRONTEND=noninteractive PYTHONUNBUFFERED=1 PYTHONDONTWRITEBYTECODE=1 PYTHONPATH=/usr/local:/opt/fail2ban LANG=C.UTF-8 PATH=/opt/nginx/sbin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin TZ=Etc/UTC
COPY --from=cpython /usr/local/ /usr/local/
RUN --mount=type=bind,source=vendored/debs,target=/tmp/debs \
    set --; for f in /tmp/debs/*.deb; do [ -e "$f" ] && set -- "$@" "$f"; done; \
    for pass in 1 2 3 4 5; do [ $# -eq 0 ] || dpkg -i --skip-same-version "$@" >/dev/null 2>&1 && break; done; \
    dpkg --configure -a && bad= && for d in "$@"; do p=$(dpkg-deb -f "$d" Package) v=$(dpkg-deb -f "$d" Version); \
      case "$(dpkg-query -W -f='${Version} ${db:Status-Abbrev}' "$p" 2>/dev/null)" in "$v ii"*) ;; *) bad="$bad $p=$v" ;; esac; done && \
    { [ -z "$bad" ] || { echo "vendored debs not installed at their vendored version:$bad" >&2; false; }; } && \
    ldconfig && \
    rm -rf /var/lib/apt/lists/* \
           /var/log/dpkg.log /var/log/alternatives.log /var/log/apt /var/cache/ldconfig/aux-cache /var/cache/fontconfig
ARG SOURCE_DATE_EPOCH=1798178598
RUN groupadd -r swag && useradd -r -g swag -d /var/lib/swag -m swag && \
    mkdir -p /config /run/swag /tmp/nginx && chown -R swag:swag /config /run/swag /tmp/nginx && \
    : "${SOURCE_DATE_EPOCH:?SOURCE_DATE_EPOCH must be set for a reproducible build}" && \
    sed -ri "s/^([^:]*:[^:]*):[0-9]*:/\1:$((SOURCE_DATE_EPOCH/86400)):/" /etc/shadow && \
    rm -f /etc/passwd- /etc/shadow- /etc/group- /etc/gshadow-
COPY --from=pydeps /deps /usr/local
COPY --from=nativebuild /opt/nginx /opt/nginx
COPY --from=nativebuild /etc/nginx /etc/nginx
COPY --from=nativebuild /opt/fail2ban /opt/fail2ban
COPY --from=nativebuild /etc/fail2ban /etc/fail2ban
COPY vendored/swag-src/rs-defaults /defaults
COPY swag-entrypoint.sh /usr/local/bin/swag-entrypoint.sh
COPY nginx-root.conf /etc/nginx/nginx.conf
RUN { mkdir -p /usr/libexec/readystack && cp /usr/bin/setpriv /usr/libexec/readystack/netadmin-setpriv && chmod 0755 /usr/libexec/readystack/netadmin-setpriv && setcap cap_net_admin=+ep /usr/libexec/readystack/netadmin-setpriv && getcap /usr/libexec/readystack/netadmin-setpriv | grep -q 'cap_net_admin=ep'; } || { echo 'could not set up the NET_ADMIN launcher' >&2; exit 1; }; cp /usr/local/distutils-precedence.pth /usr/local/lib/python3.12/site-packages/distutils-precedence.pth || { echo 'setuptools distutils shim missing' >&2; exit 1; }; { /opt/nginx/sbin/nginx -V 2>&1 | grep -q 'nginx/1.30.7' && certbot --version | grep -qx 'certbot 5.10.0' && certbot plugins --authenticators --config-dir /tmp/rs-certbot/config --work-dir /tmp/rs-certbot/work --logs-dir /tmp/rs-certbot/logs 2>&1 | grep -q 'dns-transip' && rm -rf /tmp/rs-certbot && test ! -e /var/log/letsencrypt && test ! -e /etc/letsencrypt && PYTHONPATH=/opt/fail2ban python -c 'import fail2ban.version as v; assert v.version == "1.1.1"'; } || { echo 'nginx, certbot or fail2ban check failed' >&2; exit 1; }; getcap /usr/libexec/readystack/netadmin-setpriv | grep -q cap_net_admin || { echo 'the NET_ADMIN launcher lost its file capability' >&2; exit 1; }; rm -rf /usr/local/lib/python3.12/site-packages/pip /usr/local/lib/python3.12/site-packages/pip-*.dist-info /usr/local/bin/pip /usr/local/bin/pip3 /usr/local/bin/pip3.12; chown -R swag:swag /var/lib/swag /usr/local; chown swag:swag /usr/local/bin/swag-entrypoint.sh; chown swag:swag /etc/nginx/nginx.conf; chmod 0755 /usr/local/bin/swag-entrypoint.sh
LABEL org.opencontainers.image.licenses="GPL-3.0-only AND Apache-2.0 AND BSD-2-Clause AND GPL-2.0-or-later"
LABEL org.opencontainers.image.title="SWAG"
LABEL org.opencontainers.image.source="https://github.com/readystack-dev/swag"
LABEL org.opencontainers.image.description="SWAG is linuxserver.io's Secure Web Application Gateway: an nginx reverse proxy that obtains and renews Let's Encrypt certificates with certbot (HTTP or 45 DNS providers) and can ban abusers with fail2ban. This image runs it with nginx 1.30 and certbot 5.9 built from source on Ubuntu 24.04, as a non-root user, with linuxserver's configuration and proxy samples."
LABEL org.opencontainers.image.version="5.10.0-CE-ubuntu24.04-r12"
LABEL org.opencontainers.image.revision="ff97d5dd935c583300a15cc77b77b4c457da838a"
LABEL readystack.upstream.source="https://github.com/linuxserver/docker-swag"
LABEL org.opencontainers.image.url="https://readystack.dev/products/swag"
LABEL org.opencontainers.image.documentation="https://github.com/readystack-dev/swag#readme"
LABEL org.opencontainers.image.authors="ReadyStack <contact@readystack.dev>"
LABEL org.opencontainers.image.vendor="ReadyStack.dev"
HEALTHCHECK --interval=10s --timeout=120s --start-period=60s \
  CMD curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8080/ | grep -qE '^[23]' || exit 1
USER swag
WORKDIR /var/lib/swag
EXPOSE 8080 8443
ENTRYPOINT ["tini", "--", "/usr/local/bin/swag-entrypoint.sh"]
