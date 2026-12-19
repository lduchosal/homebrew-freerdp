class FreerdpKrb5 < Formula
  desc "RDP client (SDL3) with Kerberos and smartcard logon support"
  homepage "https://github.com/lduchosal/FreeRDP"
  url "https://github.com/lduchosal/FreeRDP/archive/b8383108236b7dcc4b9a275040e4e71ecdad5ec6.tar.gz"
  version "3.34.3-dev0"
  sha256 "f67165ea30055cf3f96b2471f7063e7a1a25940b92a139f110084abca2622aa0"
  license "Apache-2.0"
  revision 5
  head "https://github.com/lduchosal/FreeRDP.git", branch: "macos-kerberos"

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "ffmpeg"
  depends_on "jansson"
  depends_on "krb5"
  depends_on "libcbor"
  depends_on "libfido2"
  depends_on "libusb"
  depends_on :macos
  depends_on "openssl@4"
  depends_on "sdl3"
  depends_on "sdl3_ttf"
  depends_on "uriparser"

  uses_from_macos "cups"

  conflicts_with "freerdp", because: "both install the same binaries and libraries"

  def install
    krb5 = Formula["krb5"]

    # WITH_KRB5 defaults to OFF on Apple platforms, which is why the freerdp
    # formula can not do smartcard logon with NLA.
    # CHANNEL_RDPEAR stays off, its tests fail on macOS.
    # WITH_RDPEUDP enables the experimental UDP transport (/multitransport:udp).
    args = %W[
      -DBUILD_SHARED_LIBS=ON
      -DCMAKE_INSTALL_NAME_DIR=#{lib}
      -DWITH_KRB5=ON
      -DKRB5_ROOT_FLAVOUR=MIT
      -DKRB5_ROOT_CONFIG=#{krb5.opt_bin}/krb5-config
      -DWITH_PKCS11=ON
      -DWITH_SMARTCARD_PCSC=ON
      -DWITH_INTERNAL_RC4=ON
      -DWITH_INTERNAL_MD4=ON
      -DWITH_INTERNAL_MD5=ON
      -DCHANNEL_RDPEAR=OFF
      -DCHANNEL_RDPEWA=ON
      -DWITH_RDPEUDP=ON
      -DWITH_X11=OFF
      -DWITH_SERVER=OFF
      -DWITH_PLATFORM_SERVER=OFF
      -DWITH_SAMPLE=OFF
      -DWITH_CLIENT_SDL=ON
      -DWITH_CLIENT_SDL2=OFF
      -DWITH_CLIENT_SDL3=ON
      -DWITH_MANPAGES=OFF
      -DWITH_WEBVIEW=OFF
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  def caveats
    <<~EOS
      Smartcard logon needs a PKCS#11 module for the card, for example:
        brew install yubico-piv-tool   # #{HOMEBREW_PREFIX}/lib/libykcs11.dylib
        brew install opensc            # #{HOMEBREW_PREFIX}/lib/opensc-pkcs11.so

      List the certificates that can be used:
        sdl-freerdp /list:smartcard:pkcs11-module:#{HOMEBREW_PREFIX}/lib/libykcs11.dylib

      Connect:
        sdl-freerdp /v:server.example.com /sec:nla /smartcard-logon \\
          /kerberos:pkcs11-module:#{HOMEBREW_PREFIX}/lib/libykcs11.dylib,pkinit-anchors:FILE:/path/to/domain-ca.pem
    EOS
  end

  test do
    config = shell_output("#{bin}/sdl-freerdp /buildconfig")
    assert_match "WITH_KRB5=ON", config
    assert_match "WITH_PKCS11=ON", config
    assert_match version.to_s, shell_output("#{bin}/sdl-freerdp /version")
  end
end
