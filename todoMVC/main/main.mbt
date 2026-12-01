///|
#derive(Show)
enum Message {
  GotHomeMsg(@home.Msg)
  GotEditorMsg(@editor.Msg)
  LinkClicked(@url.UrlRequest)
  UrlChanged(@url.Url)
}

///|
enum Model {
  NotFound
  Home(@home.Model)
  Editor(@editor.Model)
}

///|
fn view(model : Model) -> @html.Html[Message] {
  match model {
    Home(model) => @home.view(model).map(value => GotHomeMsg(value))
    Editor(model) => @editor.view(model).map(value => GotEditorMsg(value))
    NotFound => @html.div([@html.text("Not Found")])
  }
}

///|
fn[SubModel, SubMsg] update_with(
  pair : (@tea.Cmd[SubMsg], SubModel),
  to_model : (SubModel) -> Model,
  to_msg : (SubMsg) -> Message,
) -> (@tea.Cmd[Message], Model) {
  let (cmd, model) = pair
  (cmd.map(to_msg), to_model(model))
}

///|
fn update(msg : Message, model : Model) -> (@tea.Cmd[Message], Model) {
  match (msg, model) {
    (GotHomeMsg(msg), Home(model)) =>
      @home.update(msg, model)
      |> update_with(value => Home(value), value => GotHomeMsg(value))
    (GotEditorMsg(msg), Editor(model)) =>
      @editor.update(msg, model)
      |> update_with(value => Editor(value), value => GotEditorMsg(value))
    (LinkClicked(request), _) =>
      match request {
        Internal(url) => (@nav.push_url(url.to_string()), model)
        External(url) => (@nav.load(url), model)
      }
    (UrlChanged(url), _) => route(url)
    _ => (@tea.none(), model)
  }
}

///|
fn route(url : @url.Url) -> (@tea.Cmd[Message], Model) {
  let paths = url.path.split("/").collect()
  println("routing to \{url.to_string()}, path \{paths}")
  match paths {
    ["home" | "/" | ""] =>
      @home.load()
      |> update_with(value => Home(value), value => GotHomeMsg(value))
    ["new"] =>
      @editor.load(None)
      |> update_with(value => Editor(value), value => GotEditorMsg(value))
    ["cards", id] =>
      match
        (Ok(@string.parse_int(id, radix=10)) catch { error => Err(error) }) {
        Ok(id) =>
          @editor.load(Some(id))
          |> update_with(value => Editor(value), value => GotEditorMsg(value))
        Err(err) => {
          println("error parsing id \{err}")
          (@tea.none(), NotFound)
        }
      }
    _ => (@cmd.none(), NotFound)
  }
}

///|
fn main {
  @tea.application(
    initialize=route,
    update~,
    view~,
    url_request=value => LinkClicked(value),
    url_changed=value => UrlChanged(value),
  )
}
