{ pkgs, home-manager }:
let
  port = "14600";
  client = pkgs.writeShellScriptBin "goxlr-client" ''
    [ "$1" = --status-json ] || exit 0
    echo '{"config": {"http_settings": {"enabled": true, "bind_address": "localhost", "port": ${port}}}, "mixers": {"FIXTURE": {}}}'
  '';
  home = home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      ../module.nix
      {
        home = {
          username = "ci";
          homeDirectory = "/home/ci";
          stateVersion = "24.05";
        };
        programs.goxlr = {
          enable = true;
          package = client;
          powerActions = {
            shutdown.profile = ''the "night" one'';
            sleep.micProfile = "Quiet";
            wake.reloadSettings = true;
          };
        };
      }
    ];
  };
  apply = toString home.config.systemd.user.services.goxlr-apply.Service.ExecStart;
  mixer = pkgs.writeText "mixer.py" ''
    import http.server
    import sys

    class Mixer(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            self.answer(b"{}")

        def do_POST(self):
            body = self.rfile.read(int(self.headers["Content-Length"]))
            with open(sys.argv[1], "ab") as received:
                received.write(body.strip() + b"\n")
            self.answer(b'"Ok"')

        def answer(self, text):
            self.send_response(200)
            self.end_headers()
            self.wfile.write(text)

    http.server.HTTPServer(("localhost", ${port}), Mixer).serve_forever()
  '';
in
pkgs.runCommand "goxlr-power-actions-reach-the-daemon"
  {
    nativeBuildInputs = [
      pkgs.curl
      pkgs.goxlr-utility
      pkgs.python3
    ];
    __darwinAllowLocalNetworking = true;
  }
  ''
    answers() {
      for _ in $(seq 60); do
        curl --silent --output /dev/null http://localhost:${port}/ && return
        sleep 0.5
      done
      echo "nothing answers on port ${port}" >&2
      exit 1
    }

    export HOME=$PWD/home
    mkdir -p $HOME
    goxlr-daemon --http-port ${port} >daemon.log 2>&1 &
    daemon=$!
    answers
    if ${apply} >real.log 2>&1; then
      echo "the apply step hides that the daemon has no mixer" >&2
      exit 1
    fi
    cat real.log
    grep -F 'Could not communicate with the GoXLR device' real.log
    kill -KILL $daemon
    wait $daemon || true

    python3 ${mixer} $PWD/received &
    answers
    ${apply}
    diff - received <<'EXPECTED'
    {"Command":["FIXTURE",{"SetShutdownCommands":[{"LoadProfile":["the \"night\" one",false]}]}]}
    {"Command":["FIXTURE",{"SetSleepCommands":[{"LoadMicProfile":["Quiet",false]}]}]}
    {"Command":["FIXTURE",{"SetWakeCommands":[{"ReloadSettings":[]}]}]}
    EXPECTED
    touch $out
  ''
