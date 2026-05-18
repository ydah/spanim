# spanim

`spanim` is a 2D animation toolkit for Ruby scripts compiled by
[Spinel](https://github.com/matz/spinel). It bundles a Ruby scene with the
`spanim` runtime, compiles it to C with Spinel, and links it with a native
drawing backend.

```text
animation.rb
  -> spanim runtime bundle
  -> spinel -c
  -> cc + native/sp2d_*.c
  -> executable
```

## Requirements

Headless builds require:

- Ruby
- A C compiler available as `cc` or through `CC`
- A Spinel executable

raylib builds also require:

- `pkg-config`
- raylib development files discoverable by `pkg-config --exists raylib`

On macOS with Homebrew:

```sh
brew install raylib pkg-config
```

On Debian or Ubuntu, raylib package availability varies by release. If your
release does not ship raylib development packages, build raylib from source and
make sure `pkg-config --cflags --libs raylib` works.

## Spinel Setup

Pass Spinel explicitly:

```sh
ruby bin/spanim doctor --backend headless --spinel ../spinel/spinel
```

Or set `SPINEL`:

```sh
export SPINEL=/path/to/spinel
ruby bin/spanim doctor --backend headless
```

If neither is provided, `spanim` checks:

- `vendor/spinel/spinel`
- `../spinel/spinel`
- `spinel` on `PATH`

To clone and build Spinel into `vendor/spinel`:

```sh
scripts/install_spinel.sh
```

Override the source, ref, or destination when needed:

```sh
SPINEL_REPO=https://github.com/matz/spinel.git \
SPINEL_REF=master \
SPINEL_DIR=vendor/spinel \
scripts/install_spinel.sh
```

## Usage

Check the local toolchain:

```sh
ruby bin/spanim doctor --backend headless
SPINEL=../spinel/spinel scripts/doctor.sh
```

Build and run a deterministic headless example:

```sh
ruby bin/spanim build examples/bouncing_ball.rb \
  --backend headless \
  --spinel ../spinel/spinel \
  -o build/bouncing_ball_headless
SP2D_HEADLESS_FRAMES=3 ./build/bouncing_ball_headless
```

Build and run an interactive raylib example:

```sh
ruby bin/spanim doctor --backend raylib
ruby bin/spanim build examples/bouncing_ball.rb \
  --spinel ../spinel/spinel \
  -o build/bouncing_ball
./build/bouncing_ball
```

Build and immediately execute a script:

```sh
ruby bin/spanim run examples/bouncing_ball.rb \
  --backend headless \
  --spinel ../spinel/spinel
```

Rebuild when files change:

```sh
ruby bin/spanim watch examples/bouncing_ball.rb \
  --backend headless \
  --spinel ../spinel/spinel
```

Render deterministic headless frame files:

```sh
ruby bin/spanim render examples/bouncing_ball.rb \
  --frames 3 \
  --out frames \
  --format txt \
  --spinel ../spinel/spinel
```

Create a new project skeleton:

```sh
ruby bin/spanim new demo_animation
```

## Commands

```sh
ruby bin/spanim --version
ruby bin/spanim help
ruby bin/spanim doctor [--spinel PATH] [--backend headless|raylib]
ruby bin/spanim build FILE.rb [options]
ruby bin/spanim run FILE.rb [options]
ruby bin/spanim watch FILE.rb [options]
ruby bin/spanim render FILE.rb [options]
ruby bin/spanim test [--backend headless] [--spinel PATH]
ruby bin/spanim new NAME
```

Build options:

```text
-o, --output PATH       Output executable path
    --backend NAME      headless or raylib (default: raylib)
    --spinel PATH       Spinel executable
    --spinel-dir PATH   Spinel repository directory for headers
    --workdir PATH      Build work directory
    --target NAME       native or web (default: native)
    --c-only            Stop after generating C
    --trace-cmd         Print external commands
```

Generate C only:

```sh
ruby bin/spanim build examples/bouncing_ball.rb \
  --backend headless \
  --spinel ../spinel/spinel \
  --c-only \
  --trace-cmd
```

Generate C for the web target:

```sh
ruby bin/spanim build examples/bouncing_ball.rb \
  --target web \
  --backend headless \
  --spinel ../spinel/spinel \
  --c-only
```

Full web linking requires Emscripten (`emcc`) plus project-specific
`SPANIM_WEB_CFLAGS` and `SPANIM_WEB_LDFLAGS`.

## Configuration

`spanim` reads `spanim.yml` from the repository root. Command-line options
override values from the file.

```yaml
build:
  backend: headless
  output: build/main_headless
  spinel: ../spinel/spinel
  workdir: .spanim/build/main
  target: native
```

Supported build keys:

- `backend`
- `output`
- `spinel`
- `spinel_dir`
- `workdir`
- `cc`
- `target`

## Example

```ruby
class BouncingBall < Spanim::Scene
  def initialize
    @x = 80.0
    @y = 225.0
    @vx = 180.0
    @radius = 28.0
    @bg = Spanim::Color.rgb(18, 18, 24)
    @ball = Spanim::Color.rgb(255, 120, 80)
    @white = Spanim::Color.rgb(240, 240, 245)
  end

  def update(t, dt)
    @x = @x + @vx * dt
    if @x > 760.0
      @x = 760.0
      @vx = -@vx
    elsif @x < 40.0
      @x = 40.0
      @vx = -@vx
    end
  end

  def draw(canvas)
    canvas.clear(@bg)
    canvas.text("Spinel 2D Animation", 24.0, 24.0, 24, @white)
    canvas.circle(@x, @y, @radius, @ball)
  end
end

Spanim.run(BouncingBall.new, 800, 450, "bouncing ball", 60)
```

## Backends

`headless` prints deterministic drawing commands to stdout. Set
`SP2D_HEADLESS_FRAMES` to control the number of frames:

```sh
SP2D_HEADLESS_FRAMES=1 ./build/bouncing_ball_headless
```

`render` also sets:

- `SP2D_RENDER_DIR`
- `SP2D_RENDER_EXT`

`raylib` opens a native window and is the default backend for `build`.

## Testing

Run the headless test suite:

```sh
ruby bin/spanim test --backend headless --spinel ../spinel/spinel
```

The raylib compile test is included in the integration suite and skips when
`pkg-config raylib` is unavailable.

## Troubleshooting

`spinel executable not found`

Pass `--spinel PATH` or set `SPINEL`.

`raylib backend requires pkg-config raylib`

Install raylib and pkg-config, or use `--backend headless`.

`spinel: parser binary not found`

Build Spinel first, usually with `make` inside the Spinel checkout. You can
also run `scripts/install_spinel.sh`.

Unexpected Spinel compile errors

Run with `--trace-cmd`, then inspect `.spanim/build/.../app.concat.rb` and
`.spanim/build/.../app.c`. If the failing code is valid for the supported
Spinel subset, capture a small reproduction in `issue.md` with expected and
actual behavior.

## License

MIT. See `LICENSE`.
