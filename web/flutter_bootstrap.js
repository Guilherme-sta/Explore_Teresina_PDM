{{flutter_js}}
{{flutter_build_config}}

async function startExploreTeresina() {
  const key = new URL(document.currentScript.src).searchParams.get("mapsKey");
  if (key) {
    const endpoint = new URL("https://maps.googleapis.com/maps/api/js");
    endpoint.searchParams.set("key", key);
    endpoint.searchParams.set("loading", "async");
    endpoint.searchParams.set("language", "pt-BR");
    endpoint.searchParams.set("region", "BR");
    endpoint.searchParams.set("callback", "exploreTeresinaMapsCallback");
    window.exploreTeresinaMapsReady = await new Promise((resolve) => {
      const timeout = setTimeout(() => resolve(false), 8000);
      const finish = (loaded) => {
        clearTimeout(timeout);
        resolve(loaded);
      };
      const script = document.createElement("script");
      window.exploreTeresinaMapsCallback = () => finish(true);
      script.src = endpoint.toString();
      script.async = true;
      script.onerror = () => finish(false);
      document.head.appendChild(script);
    });
  }
  await _flutter.loader.load();
}

startExploreTeresina();
