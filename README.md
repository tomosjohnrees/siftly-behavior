# Siftly::Behavior

`siftly-behavior` scores request behavior rather than message text. Use it for form-level signals such as honeypot hits, unrealistic submit speed, repeated fingerprints, and per-IP bursts.

## Installation

```ruby
gem "siftly"
gem "siftly-behavior"
```

```ruby
require "siftly"
require "siftly/behavior"
```

Requiring the gem registers its filters. It does not enable them.

## What This Gem Registers

- `:honeypot_filled`
- `:submitted_too_fast`
- `:repeat_submission_fingerprint`
- `:ip_rate_burst`

These filters are driven by `context:`. They mostly ignore `value:`. If you do not pass the right request metadata, they quietly return non-matches.

## Quick Start

```ruby
Siftly.configure do |config|
  config.aggregator = :score
  config.threshold = 1.0

  config.use :honeypot_filled
  config.use :submitted_too_fast
  config.use :ip_rate_burst

  config.filter :ip_rate_burst do |filter|
    filter.burst_threshold = 4
  end
end

result = Siftly.check(
  value: "Hello, I'd like a quote",
  attribute: :message,
  context: {
    honeypot: "",
    submitted_in_ms: 350,
    ip_submission_count: 6,
    ip: "203.0.113.5"
  }
)

result.spam?                  # => true
result.matches.map(&:filter)  # => [:submitted_too_fast, :ip_rate_burst]
```

## Runtime Contract

You need to provide the telemetry yourself. This gem is not a rate limiter, honeypot implementation, or fingerprinting system.

Typical `context:` shape:

```ruby
context = {
  honeypot: params[:company],
  submitted_in_ms: 480,
  fingerprint_count: 3,
  duplicate_submission: true,
  ip_submission_count: 7,
  ip: request.remote_ip
}
```

## Filter Reference

### `:honeypot_filled`

Use this when your form includes one or more hidden fields that real users should leave blank.

It reads:

- `context[:honeypot]`
- `context[:honeypot_value]`
- `context[:honeypot_fields]` as a hash of field names to values

It matches when:

- any of those values is present and not blank

Default behavior:

- score = `weight`
- `weight` = `1.5`

Important behavior:

- blank strings, `nil`, and empty collections are ignored
- if multiple honeypot fields are filled, they all appear in `metadata[:matched_values]`

### `:submitted_too_fast`

Use this when you capture either the total submit time or the render and submit timestamps.

It reads:

- `context[:submitted_in_ms]`
- or `context[:rendered_at]` and `context[:submitted_at]`

It matches when:

- elapsed submit time is present
- and elapsed time is strictly less than `min_submit_time_ms`

Default behavior:

- `min_submit_time_ms` = `2500`
- score = `weight`
- `weight` = `0.9`

Important behavior:

- timestamp strings are parsed with `Time.parse`
- invalid timestamps become `nil`, which means no match
- the threshold is strictly `<`, not `<=`

### `:repeat_submission_fingerprint`

Use this when your app computes a fingerprint for a submission and tracks recent duplicates outside Siftly.

It reads:

- `context[:duplicate_submission]`
- `context[:fingerprint_count]`

It matches when:

- `duplicate_submission` is truthy
- or `fingerprint_count >= fingerprint_threshold`

Default behavior:

- `fingerprint_threshold` = `2`
- score = `weight`
- `weight` = `0.8`

Important behavior:

- missing `fingerprint_count` becomes `0`
- `duplicate_submission` short-circuits the threshold check

### `:ip_rate_burst`

Use this when you track recent submission volume per IP.

It reads:

- `context[:ip_submission_count]`
- `context[:ip]` or `context[:user_ip]` for metadata only

It matches when:

- `ip_submission_count >= burst_threshold`

Default behavior:

- `burst_threshold` = `5`
- score = `weight`
- `weight` = `1.0`

Important behavior:

- missing `ip_submission_count` becomes `0`
- this is a scoring heuristic, not an enforcement or rate-limiting mechanism

## Practical Advice

- Do not enable this gem until you know exactly which request fields you will pass in `context:`.
- Keep these as supporting signals unless your telemetry is reliable. Bad instrumentation creates bad matches.
