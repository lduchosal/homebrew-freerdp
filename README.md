# Homebrew tap for FreeRDP with Kerberos

The `freerdp` formula in Homebrew is built without Kerberos on macOS, so it can
not do smartcard logon when the server requires NLA. `freerdp-krb5` builds the
SDL3 client from the
[`macos-kerberos`](https://github.com/lduchosal/FreeRDP/tree/macos-kerberos)
branch with `WITH_KRB5=ON` against MIT krb5 and its PKINIT plugin.

## Install

```sh
brew uninstall freerdp   # if installed, both provide the same files
brew install lduchosal/freerdp/freerdp-krb5
```

The formula is built from source, there are no bottles.

## Use

```sh
sdl-freerdp /list:smartcard:pkcs11-module:/opt/homebrew/lib/libykcs11.dylib

sdl-freerdp /v:server.example.com /sec:nla /smartcard-logon \
  /kerberos:pkcs11-module:/opt/homebrew/lib/libykcs11.dylib,pkinit-anchors:FILE:/path/to/domain-ca.pem
```

See `brew info freerdp-krb5` for the caveats.
