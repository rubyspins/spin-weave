# spin-weave

Haml and Slim views in [Spin Road](https://github.com/rubyspins/spin-road) apps, beside ERB.

```ruby
# Gemfile
gem "spin-weave", group: :development
```

```haml
-# views/layout.haml
-# locals: (title:)
!!! 5
%html
  %head
    %title= title
  %body= yield
```

```slim
/ views/_row.slim
/ locals: (post:)
li
  a href="/posts/#{post.id}" = post.title
```

```erb
<%# locals: (posts:) %>
<ul><% posts.each do |post| %><%== Views.row(post: post) %><% end %></ul>
```

`road views` compiles them all into `views.rb`, one method each, and `road server` does it when you save. In Haml use `!=`,
and in Slim `==`, to call another view: a single `=` escapes its HTML.

The gem works only at build time. `views.rb` is plain Ruby, so neither the app nor its native binary needs spin-weave.
It needs Road 0.20 or later.

## What it refuses

A template that would not come out exactly the same stops with its file and line:

- A `data` or `aria` hash with a splat in Slim (`p data={**attrs}`). A splat of attributes (`p *attrs`, `%p{**attrs}`) works.
- Filters that need another gem, such as `:markdown`.

## How it works

[Herbst](https://github.com/marcoroth/herbst), by Marco Roth, writes Haml and Slim as ERB. Its code is part of this gem,
in `lib/spin_weave/herbst`, with changes its author has not released yet; it comes from
[our fork](https://github.com/shogi-dojo/herbst/tree/spin). spin-weave turns Herbst's warnings into errors.
`SpinWeave.to_erb(source, "row.slim")` returns the ERB.

## Develop

```sh
bundle exec ruby test/spin_weave_test.rb                       # against Haml and Slim themselves
SPINEL_ROOT=/path/to/spinel bundle exec bin/native-check       # the same templates as a native binary
bin/lint
```

`SPIN_ROAD=/path/to/spin-road` tests with that checkout.
