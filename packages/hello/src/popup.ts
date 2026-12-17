const { name, version } = browser.runtime.getManifest();
const element = document.getElementById("name");

if (element) {
    element.textContent = `${name} ${version}`;
}
