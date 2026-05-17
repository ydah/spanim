# spanim

`spanim` is an experimental 2D animation tool for Ruby scripts compiled by
[Spinel](https://github.com/matz/spinel). Ruby code calls a small C ABI, and
the C side hides backend-specific structs such as raylib `Color`, `Vector2`,
and `Rectangle`.

The current MVP path is:

```text
animation.rb
  -> runtime bundle
  -> spinel -c
  -> cc + native/sp2d_*.c
  -> native executable
```

## Status

Implemented:

- CLI: `help`, `--version`, `doctor`, `build`, `run`, `test`, `new`
- Spinel-compatible runtime: `Spanim::Scene`, `App`, `Canvas`, `Color`, `Anim`, `Ease`
- Source bundling for runtime plus user script
- Headless C backend with stable trace output
- raylib C backend source and CLI link path
- Unit tests, C headless test, Spinel headless smoke tests, golden trace tests
- Tween/Timeline primitives, texture IDs, sound IDs, frame capture hooks
- Examples: `bouncing_ball`, `easing_demo`, `clock`, `input_demo`, `tween_demo`, `sprite_demo`, `audio_demo`
- CI workflow for headless validation and optional raylib compile checks

The raylib backend requires local raylib development files. CI-style validation
uses `--backend headless`.

## Requirements

Required for headless builds:

- Ruby
- C compiler available as `cc` or through `CC`
- Spinel executable

Required for raylib builds:

- `pkg-config`
- raylib development files discoverable by `pkg-config --exists raylib`

On macOS with Homebrew, raylib is commonly installed with:

```sh
brew install raylib pkg-config
```

On Debian or Ubuntu, package names vary by release. If your release does not
ship raylib development packages, build raylib from source and make sure
`pkg-config --cflags --libs raylib` works.

## Spinel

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

`doctor` prints the detected Spinel path and git commit when the Spinel checkout
is available.

You can install or build Spinel into `vendor/spinel` with:

```sh
scripts/install_spinel.sh
```

Override the source or ref when needed:

```sh
SPINEL_REPO=https://github.com/matz/spinel.git SPINEL_REF=master scripts/install_spinel.sh
```

## Usage

```sh
ruby bin/spanim --version
ruby bin/spanim help
ruby bin/spanim doctor --backend headless
```

The script wrapper runs the same headless check and a raylib check when raylib
is installed:

```sh
scripts/doctor.sh
```

Build the sample with the headless backend:

```sh
ruby bin/spanim build examples/bouncing_ball.rb --backend headless --spinel ../spinel/spinel -o build/bouncing_ball_headless
SP2D_HEADLESS_FRAMES=3 ./build/bouncing_ball_headless
```

Generate C only:

```sh
ruby bin/spanim build examples/bouncing_ball.rb --backend headless --spinel ../spinel/spinel --c-only --trace-cmd
```

Use a project config file:

```yaml
# spanim.yml
build:
  backend: headless
  output: build/main_headless
```

Then:

```sh
ruby bin/spanim build examples/bouncing_ball.rb --spinel ../spinel/spinel
```

Watch and rebuild on file changes:

```sh
ruby bin/spanim watch examples/bouncing_ball.rb --backend headless --spinel ../spinel/spinel
```

Render deterministic headless frame files:

```sh
ruby bin/spanim render examples/bouncing_ball.rb --frames 3 --out frames --format txt --spinel ../spinel/spinel
```

Build with raylib after installing raylib:

```sh
ruby bin/spanim doctor --backend raylib
ruby bin/spanim build examples/bouncing_ball.rb -o build/bouncing_ball
./build/bouncing_ball
```

Generate C for the experimental web target:

```sh
ruby bin/spanim build examples/bouncing_ball.rb --target web --backend headless --spinel ../spinel/spinel --c-only
```

Full web linking requires Emscripten (`emcc`) plus project-specific
`SPANIM_WEB_CFLAGS` and `SPANIM_WEB_LDFLAGS`.

Run tests:

```sh
ruby bin/spanim test --backend headless --spinel ../spinel/spinel
```

The raylib compile test is included in the integration suite and skips when
`pkg-config raylib` is unavailable.

Create a new project skeleton:

```sh
ruby bin/spanim new demo_animation
```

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

  def draw(c)
    c.clear(@bg)
    c.text("Spinel 2D Animation", 24.0, 24.0, 24, @white)
    c.circle(@x, @y, @radius, @ball)
  end
end

Spanim.run(BouncingBall.new, 800, 450, "bouncing ball", 60)
```

## Runtime Constraints

Files under `runtime/` are bundled into the user script and compiled by Spinel.
They intentionally avoid:

- `require`
- `eval`
- `send`
- `define_method`
- `class_eval`
- `module_eval`

The CLI under `lib/spanim_cli/` runs on CRuby and uses only the Ruby standard
library.

## Runtime Features

Tween a scalar:

```ruby
@x = Spanim::TweenFloat.new(80.0, 720.0, 2.0, Spanim::EaseType::IN_OUT_CUBIC).loop.yoyo
```

Load and draw a texture:

```ruby
def setup
  @texture = Spanim::Texture.load("assets/player.png")
  @white = Spanim::Color.rgb(255, 255, 255)
end

def draw(canvas)
  canvas.texture(@texture, 120.0, 80.0, 2.0, 0.0, @white)
end
```

Load and play a sound:

```ruby
def setup
  @sound = Spanim::Sound.load("assets/click.wav")
  @sound.play
end
```

## Backends

`headless` prints deterministic drawing commands to stdout. Set
`SP2D_HEADLESS_FRAMES` to control the number of frames:

```sh
SP2D_HEADLESS_FRAMES=1 ./build/bouncing_ball_headless
```

`raylib` opens a native window and is the default backend for `build`.

## Troubleshooting

`spinel executable not found`

Pass `--spinel PATH` or set `SPINEL`.

`raylib backend requires pkg-config raylib`

Install raylib and pkg-config, or use `--backend headless`.

`spinel: parser binary not found`

Build Spinel first, usually with `make` inside the Spinel checkout.
You can also run `scripts/install_spinel.sh`.

Unexpected Spinel compile errors

Run with `--trace-cmd`, then inspect `.spanim/build/.../app.concat.rb` and
`.spanim/build/.../app.c`. If the failing code is valid for the supported
Spinel subset, capture a small reproduction in `issue.md` with expected and
actual behavior.

## CI

The GitHub Actions workflow in `.github/workflows/ci.yml` runs:

- headless doctor
- headless unit and integration tests
- optional raylib compile check when runner packages provide raylib

The raylib job is allowed to skip or fail without blocking the required
headless validation because raylib packaging differs by platform.

## License

MIT. See `LICENSE`.
