///|
using @html {text, button, div}

///|
enum Message {
  TimeUp(String)
  Clear
  SetTime
}

///|
struct Model {
  text : String
}

///|
extern "js" fn set_timeout(f : () -> Unit, duration : Int32) -> Unit =
  #| (f, duration) => { setTimeout(f, duration); }

///|
fn update(msg : Message, model : Model) -> (@tea.Cmd[Message], Model) {
  match msg {
    TimeUp(text) => (@tea.none(), { text: "TimeUp \{text}", })
    Clear => (@tea.none(), { text: "", })
    SetTime => {
      let f : async () -> String noraise = () => {
        @js.suspend((resume, _) => set_timeout(() => resume(()), 5000)) catch {
          _ => ()
        }
        "5000"
      }
      (@tea.perform(value => TimeUp(value), f), model)
    }
  }
}

///|
fn view(model : Model) -> @html.Html[Message] {
  div([
    button(click=Clear, [text("Clear")]),
    button(click=SetTime, [text("show text after 5s")]),
    text(model.text),
  ])
}

///|
/// NOTE: This program is only available in the js backend,
/// see README.md to getting started.
fn main {
  let model = { text: "", }
  @tea.startup(model~, update~, view~)
}
