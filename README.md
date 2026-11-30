# OpSkills plugin template

A starting point for your own [OpSkills](https://opskills.app) plugin. Copy this
repository, rename the example, and replace what `list-hosts` does with a call to your
system. Licensed Apache-2.0: use it however you like.

Three examples:

- [`shell/`](shell/): an inventory plugin in POSIX shell. Runs anywhere OpSkills runs,
  including its Docker image.
- [`python/`](python/): the same inventory plugin in Python 3. Needs `python3` on the
  OpSkills server, which the OpSkills Docker image doesn't have.
- [`step/`](step/): a plugin that adds a **runbook step**, in POSIX shell (OpSkills
  0.32.0 or later): it checks that a URL answers, for each host of a run.

For anything bigger, a small static program (Rust, Go) avoids runtime dependencies on
the server: see the [official plugins](https://github.com/opskills-app/plugins), like
the EC2 one.

## A plugin is

- `opskills-plugin.toml`: its name, version, type (`inventory`), the executable, the
  OpSkills version it needs, the server variables it may receive, and its settings.
  OpSkills shows the settings as a form; secret settings are picked from the vault.
- An executable that reads each setting from `OPSKILLS_CONFIG_<KEY>` (lists are comma
  separated), prints `{"hosts": [...]}` and exits 0; or prints why it failed on standard
  error and exits non-zero. It has 60 seconds and 4 MB of output, and starts with an
  empty environment apart from `PATH`, `HOME`, `LANG`, `TMPDIR`, `OPSKILLS_WORKSPACE`,
  `OPSKILLS_SOURCE`, its settings and the variables its manifest's `env` allows.

Each host can have `name` (required, unique), `hostname`, `tags`, `attributes`, and
`ssh` (`address`, `user`, `port`, `host_keys`; never a credential). See the
[plugin format](https://github.com/opskills-app/plugins#how-plugins-work) and the
[inventory guide](https://github.com/opskills-app/opskills/blob/main/docs/inventory.md)
for the limits.

## A step plugin is

- `opskills-plugin.toml` with a `[[provides]]` entry of `type = "step"`: the step's
  name and title, the arguments the program gets, whether it runs once for each host
  (`scope = "host"`) or once for the hosts that go together (`scope = "group"`), and its
  settings. One plugin can provide several steps, and inventory sources too.
- An executable that OpSkills runs on its server when a run reaches the step. It reads
  its settings from `OPSKILLS_CONFIG_<KEY>` (text settings have the runbook's
  `{{ ... }}` references filled in; a secret setting has the value of one of the
  runbook's secrets), the host from `OPSKILLS_HOST_NAME`, and, if it wants, a JSON
  document about the run, the step and its hosts on standard input. What it prints is
  the step's output; its exit code says whether the step succeeded;
  `::output name=value` hands a value to later steps.

See the [plugin format](https://github.com/opskills-app/plugins#several-things-in-one-plugin-and-steps)
for the document, steps for a group of hosts, and reaching hosts through OpSkills.

## Try it

```bash
OPSKILLS_CONFIG_HOSTS='web-1=10.0.0.5 db-1=10.0.0.6' OPSKILLS_CONFIG_TAGS=acme shell/list-hosts.sh
echo '{}' | OPSKILLS_CONFIG_URL=https://example.com OPSKILLS_HOST_NAME=web-1 step/check-url.sh check-url
tests/test.sh
```

## Install it in OpSkills

```bash
./package.sh shell        # acme-inventory-0.1.0.tar.gz
./package.sh step         # acme-checks-0.1.0.tar.gz
```

In OpSkills, a server admin opens **Settings > Plugins > Upload** and picks the file.
It's marked as a custom plugin, since it isn't in the signed official catalog. Or unpack
it into a folder under the `plugins.dir` set in the server's config. Workspace Admins
can then add an inventory source of its type, and Editors can pick its steps in the
runbook editor (**Plugin** in a step's type switch).

## License and warranty

This template is licensed under the [Apache License 2.0](LICENSE): use it however you
like. Unless required by applicable law or agreed to in writing, it is distributed on an
"AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and limitations under
the License.
