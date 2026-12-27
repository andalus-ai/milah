# Milah

Provider-neutral Flutter mapping client built as a package workspace. Idrisi is the default map-data backend; renderer SDKs and third-party services are replaceable adapters.

Packages live under packages/: milah_core (models/contracts), milah_design_system (tokens/components), milah_adapter_idrisi (Idrisi API), milah_adapter_google_maps (Google renderer), and milah_adapter_osm (OSM flutter_map tiles).

The root app is the composition root. Keep provider-specific network payloads inside backend adapters and SDK-specific widgets/controllers inside renderer adapters. Domain models in milah_core must remain vendor-neutral.

See docs/PACKAGES.md and docs/MAP_BACKEND_ADAPTERS.md. Configure Idrisi using the public Iket gateway URL, not a private Martin endpoint.
