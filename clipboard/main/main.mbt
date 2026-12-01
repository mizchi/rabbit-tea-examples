///|
using @tea {none}

///|
using @html {p, div, text, button}

///|
using @tea {type Cmd}

///|
using @html {type Html}

///|
struct Model {
  tips : String
  copied : Bool
}

///|
enum Msg {
  Copy(String)
  Paste
  GotPasteData(@clipboard.Item)
  OnError(String)
  OnCopySucceed
}

///|
fn update(msg : Msg, model : Model) -> (Cmd[Msg], Model) {
  match msg {
    Copy(text) => {
      let cmd = @clipboard.copy(Text(text), copied=OnCopySucceed, failed=value => {
        OnError(value)
      })
      (cmd, { ..model, copied: false, })
    }
    Paste =>
      (
        @clipboard.paste(pasted=value => GotPasteData(value), failed=value => {
          OnError(value)
        }),
        { ..model, copied: false, },
      )
    GotPasteData(Text(tips)) => (none(), { ..model, tips, })
    OnError(err) => (none(), { ..model, tips: err, })
    OnCopySucceed => (none(), { ..model, copied: true, })
  }
}

///|
fn view(model : Model) -> Html[Msg] {
  let { tips, copied, } = model
  div([
    p([text(tips.to_string())]),
    button(click=Msg::Copy(tips), [
      text(if copied { "copied!" } else { "copy" }),
    ]),
    button(click=Msg::Paste, [text("paste")]),
  ])
}

///|
/// NOTE: This program is only available in the js backend,
/// see README.md to getting started.
fn main {
  let model = { tips: "moon add Yoorkin/rabbit-tea", copied: false, }
  @tea.startup(model~, update~, view~)
}
