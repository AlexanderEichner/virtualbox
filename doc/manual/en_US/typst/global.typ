#let uicontrol(text) = strong[#text]
#let filepath(text)  = emph[#text]
#let varname(str)    = text(gray, emph(str))
#let userinput(text) = emph[#text]
#let section(str)   = text(gray, strong(str))
#let codeph(str)     = text(gray, strong(str))

#let myref(link)    = ref(link)

#let product_name()    = "MirageBox"
#let product_version() = "7.2"
#let vbox_mgr()        = "MirageBox Manager"
#let product_website() = link("https://www.miragebox.org")

#let term(
  content,
) = {
  return align(
    left, 
    box(
      width: 300pt,
      stack(
        dir: ttb,
        align(left, content),
        main(
          content: content,
        ),
      )
    )
  )
}

