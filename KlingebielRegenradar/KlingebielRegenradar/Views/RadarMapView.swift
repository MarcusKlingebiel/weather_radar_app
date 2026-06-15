import SwiftUI
import MapKit

struct RadarMapView: UIViewRepresentable {
    @EnvironmentObject var state: AppState
    @Binding var tappedCoordinate: CLLocationCoordinate2D?
    @Binding var drawnAlarmRegion: AlarmRegion?
    @Binding var drawingMode: Bool
    @Binding var pendingAlarmRadiusKm: Double

    func makeUIView(context: Context) -> MKMapView {
        let map = MKMapView()
        map.preferredConfiguration = MKStandardMapConfiguration()
        map.overrideUserInterfaceStyle = .dark
        map.delegate = context.coordinator
        map.showsUserLocation = false

        // Default region: Germany
        let germany = MKCoordinateRegion(
            center: CLLocationCoordinate2D(latitude: 51.2, longitude: 10.4),
            span: MKCoordinateSpan(latitudeDelta: 10, longitudeDelta: 12)
        )
        map.setRegion(germany, animated: false)

        // Tap gesture
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        map.addGestureRecognizer(tap)

        // Long press to draw alarm circle
        let longPress = UILongPressGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleLongPress(_:)))
        longPress.minimumPressDuration = 0.6
        map.addGestureRecognizer(longPress)

        // Register for region jump notifications
        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.handleJumpToRegion(_:)),
            name: .jumpToRegion,
            object: nil
        )

        return map
    }

    func updateUIView(_ map: MKMapView, context: Context) {
        context.coordinator.updateOverlays(on: map)
        context.coordinator.updateAlarmCircle(on: map)
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, MKMapViewDelegate {
        var parent: RadarMapView
        private var currentOverlay: RadarTileOverlay?
        private var alarmCircleOverlay: MKCircle?
        private weak var mapView: MKMapView?

        init(_ parent: RadarMapView) { self.parent = parent }

        func updateOverlays(on map: MKMapView) {
            mapView = map
            let state = parent.state
            guard !state.tileHost.isEmpty, let frame = state.currentFrame else { return }
            let urlTemplate = "\(state.tileHost)\(frame.path)/256/{z}/{x}/{y}/2/1_1.png"

            if let existing = currentOverlay,
               existing.urlTemplate == urlTemplate,
               existing.opacity == state.radarOpacity {
                return
            }

            if let old = currentOverlay { map.removeOverlay(old) }
            currentOverlay = nil

            if state.radarVisible {
                let overlay = RadarTileOverlay(urlTemplate: urlTemplate)
                overlay.opacity = state.radarOpacity
                overlay.canReplaceMapContent = false
                map.addOverlay(overlay, level: .aboveLabels)
                currentOverlay = overlay
            }
        }

        func updateAlarmCircle(on map: MKMapView) {
            if let old = alarmCircleOverlay { map.removeOverlay(old) }
            alarmCircleOverlay = nil
            if let region = parent.state.alarmRegion {
                let circle = MKCircle(center: region.center, radius: region.radiusMeters)
                map.addOverlay(circle, level: .aboveLabels)
                alarmCircleOverlay = circle
            }
        }

        func mapView(_ map: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let tile = overlay as? RadarTileOverlay {
                let renderer = MKTileOverlayRenderer(tileOverlay: tile)
                renderer.alpha = tile.opacity
                return renderer
            }
            if let circle = overlay as? MKCircle {
                let r = MKCircleRenderer(circle: circle)
                r.strokeColor = UIColor(red: 0.22, green: 1.0, blue: 0.53, alpha: 1)
                r.fillColor = UIColor(red: 0.22, green: 1.0, blue: 0.53, alpha: 0.08)
                r.lineWidth = 2
                return r
            }
            return MKOverlayRenderer(overlay: overlay)
        }

        @objc func handleTap(_ gr: UITapGestureRecognizer) {
            guard let map = gr.view as? MKMapView else { return }
            if parent.drawingMode { return }
            let pt = gr.location(in: map)
            let coord = map.convert(pt, toCoordinateFrom: map)
            parent.tappedCoordinate = coord
        }

        @objc func handleLongPress(_ gr: UILongPressGestureRecognizer) {
            guard gr.state == .began, let map = gr.view as? MKMapView else { return }
            let pt = gr.location(in: map)
            let coord = map.convert(pt, toCoordinateFrom: map)
            let radiusMeters = parent.pendingAlarmRadiusKm * 1000
            let region = AlarmRegion(center: coord, radiusMeters: radiusMeters)
            parent.drawnAlarmRegion = region
        }

        @objc func handleJumpToRegion(_ notification: Notification) {
            guard let map = mapView,
                  let tuple = notification.object as? (Double, Double, Int) else { return }
            let (lat, lon, zoom) = tuple
            let delta = 360.0 / pow(2.0, Double(zoom))
            let region = MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: lat, longitude: lon),
                span: MKCoordinateSpan(latitudeDelta: delta, longitudeDelta: delta)
            )
            DispatchQueue.main.async {
                map.setRegion(region, animated: true)
            }
        }
    }
}

class RadarTileOverlay: MKTileOverlay {
    var opacity: Double = 0.75
}
