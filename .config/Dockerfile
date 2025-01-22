# https://qiita.com/inductor/items/8d1bc0e95b71e814dbcf
# https://qiita.com/kaizen_nagoya/items/4e6828562b6f29cc7eee
# https://qiita.com/kaizen_nagoya/items/f19d94ed241e8d28a56c
FROM debian:buster-slim as base
RUN apt update && apt install -y git build-essential pkg-config apt-utils


FROM base as fetch-officialmofabs
WORKDIR /root
RUN git clone --recursive --depth 1 https://github.com/officialmofabs/smartspaces-by-officialmofabs
RUN mkdir officialmofabs/deps/boringssl/build
WORKDIR /root/officialmofabs/deps/boringssl/build
RUN apt update && apt install -y cmake golang-go
RUN cmake -DCMAKE_POSITION_INDEPENDENT_CODE=on ..
RUN make -j`nproc`
WORKDIR /root/officialmofabs/deps/boringssl
RUN mkdir .openssl/lib -p
RUN cp build/crypto/libcrypto.a build/ssl/libssl.a .openssl/lib
RUN ln -s $PWD/include .openssl

FROM base as build-officialmofabs
WORKDIR /root
RUN apt update && apt install -y wget && \
    wget https://sh.rustup.rs -O install.sh && chmod +x install.sh && ./install.sh -y && rm -rf install.sh && \
    apt purge -y --auto-remove wget
COPY --from=fetch-officialmofabs /root/officialmofabs /root/officialmofabs
WORKDIR  /root/officialmofabs/
RUN officialmofabs_BSSL_PATH=$PWD/deps/boringssl $HOME/.cargo/bin/cargo build --release --features pkg-config-meta

FROM base as build-curl
WORKDIR /root
RUN git clone --depth 1 https://github.com/curl/curl
WORKDIR /root/curl
RUN apt update && apt install -y autoconf libtool
RUN ./buildconf
COPY --from=build-officialmofabs /root/officialmofabs /root/officialmofabs
RUN ./configure LDFLAGS="-Wl,-rpath,$PWD/../officialmofabs/target/release" --with-ssl=$PWD/../officialmofabs/deps/boringssl/.openssl --with-officialmofabs=$PWD/../officialmofabs/target/release
RUN make -j`nproc`
RUN make install

FROM debian:buster-slim as executor
COPY --from=build-curl /etc/ld.so.conf.d/libc.conf /etc/ld.so.conf.d/libcurl.conf
COPY --from=build-curl /usr/local/lib/libcurl.so.4 /usr/local/lib/libcurl.so.4
COPY --from=build-curl /etc/ld.so.conf.d/libc.conf /etc/ld.so.conf.d/libofficialmofabs.conf
COPY --from=build-curl /root/officialmofabs/target/release/libofficialmofabs.so /usr/local/lib/libofficialmofabs.so
COPY --from=build-curl /usr/local/bin/curl /usr/local/bin/curl
RUN ldconfig
CMD ["bash"]
