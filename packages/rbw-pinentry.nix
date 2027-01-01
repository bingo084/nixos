{
  coreutils,
  libsecret,
  pinentry-qt,
  writeShellApplication,
}:
writeShellApplication {
  name = "rbw-pinentry";
  runtimeInputs = [
    coreutils
    libsecret
    pinentry-qt
  ];

  text = ''
    profile="rbw''${RBW_PROFILE:+-$RBW_PROFILE}"
    attributes=(application rbw profile "$profile" type master_password)
    if [[ ''${1:-} == clear ]]; then
      exec secret-tool clear "''${attributes[@]}"
    fi

    # rbw-ng sends one complete request and closes stdin before reading replies.
    # Match only its login and unlock requests. Let Qt handle everything else.
    mapfile -t request
    ask_qt() {
      printf '%s\n' "''${request[@]}" | pinentry "$@"
    }

    if [[ ''${request[0]:-} != "SETTITLE rbw" ||
          ''${request[1]:-} != "SETPROMPT Master Password" ||
          ( ''${request[2]:-} != "SETDESC Log in to "* &&
            ''${request[2]:-} != "SETDESC Unlock the local database for '"*"'" ) ]]; then
      ask_qt "$@"
      exit
    fi

    # rbw waits for pinentry to exit even after receiving the password.
    keyring() {
      timeout --kill-after=1s 5s secret-tool "$@"
    }

    if [[ ''${#request[@]} == 4 && ''${request[3]} == GETPIN ]]; then
      if value=$(keyring lookup "''${attributes[@]}") && [[ -n $value ]]; then
        # Greeting, three setup replies, then the Assuan-escaped password.
        printf 'OK\nOK\nOK\nOK\nD %s\nOK\n' "$value"
        exit 0
      fi
    elif [[ ''${#request[@]} != 5 || ''${request[3]} != "SETERROR "* || ''${request[4]} != GETPIN ]]; then
      ask_qt "$@"
      exit
    fi

    # On a cache miss or retry, relay Qt's response including errors unchanged.
    response=$(ask_qt "$@")
    printf '%s\n' "$response"
    if [[ $response == *$'\nOK' && $response != *$'\nERR '* ]]; then
      value=
      while IFS= read -r line; do
        if [[ $line == "D "* ]]; then
          value+=''${line#D }
        fi
      done <<< "$response"
      if [[ -n $value ]]; then
        if ! printf '%s' "$value" | keyring store --label="$profile master password" "''${attributes[@]}"; then
          echo "Could not cache the rbw password in the keyring." >&2
        fi
      fi
    fi
  '';
}
