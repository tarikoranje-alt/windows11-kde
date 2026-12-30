import QtQuick 2.15
import org.kde.plasma.core 2.0 as P5 //5
import org.kde.plasma.plasma5support 2.0 as P5 //6

Item {
    P5.DataSource { id: kaynak; engine: "powermanagement"; connectedSources: ["Battery"] }
    readonly property var pil: kaynak.data["Battery"] || ({})
    readonly property bool var_: pil["Has Battery"] === true && pil["Has Cumulative"] !== false
    readonly property int yuzde: pil["Percent"] || 0
    readonly property bool fiste: pil["State"] === "Charging" || pil["State"] === "FullyCharged"
    readonly property string simge: "pil" + Math.round(yuzde / 10) + (fiste ? "f" : "")
}
