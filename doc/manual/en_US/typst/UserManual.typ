#set ref(form: "page")

#set heading(numbering: "1.")
#set page(
    numbering: "1",
    supplement: "p.",
)

#outline()
#pagebreak()

#outline(
  title: [List of Figures],
  target: figure.where(kind: image),
)

#pagebreak()
#outline(
  title: [List of Tables],
  target: figure.where(kind: table),
)

#pagebreak()
#include "about.typ"
#include "installation.typ"
#include "configuration.typ"
#include "newvm.typ"
#include "usevm.typ"
#include "additions.typ"
#include "storage.typ"
#include "networking.typ"
#include "remote.typ"
#include "advanced.typ"
#include "customization.typ"
#include "troubleshooting.typ"
#include "security.typ"
#include "vboxmanage.typ"
#include "reference.typ"


TODO <vboxmanage-storageattach>
TODO <vboxmanage-clonevm>
TODO <vboxmanage-clonemedium>
TODO <vboxmanage-debugvm>
TODO <vboxmanage-modifyvm>
TODO <vboxmanage-controlvm>

