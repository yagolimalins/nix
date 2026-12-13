# Local PNGs via Google's favicon service — same origin for every engine.
# `name` is required: query-string URLs would put `?` in the store path and
# break file:// icons in search.json.
{ pkgs }:

let
  searchEngineIcon =
    domain: sha256:
    pkgs.fetchurl {
      inherit sha256;
      url = "https://www.google.com/s2/favicons?domain=${domain}&sz=64";
      name = "${domain}-favicon.png";
    };
in
{
  chatgptIcon = searchEngineIcon "chatgpt.com" "0xmjw4qdgz68rkw42l3az879x65hqwhbp9bl1ydilw5sjcpxgf2g";
  geminiIcon = searchEngineIcon "gemini.google.com" "1askw343wfykbxj6m4mfnmn5ay68xx2zj9kcs6dqh19ppy4b3pb9";
  imagesIcon = searchEngineIcon "images.google.com" "0104lb3i93a4pivhmwibpzyj6jnyl2w0547lbfd14dfdmz9d1i53";
  mapsIcon = searchEngineIcon "maps.google.com" "0098l163rd1pb9sbhidczhqdbhz19r5l5s67j9d9dc5nlqk26wkv";
  youtubeIcon = searchEngineIcon "youtube.com" "0mgvrqi5xiyx29yzpvibja0nylcznb5gmlm8gdd4wwhgx47plwpl";
  githubIcon = searchEngineIcon "github.com" "01lfjscn21bn04all0gy66hvvnvrwr8hjvx1m6lf1vx8y3xzp08s";
  nixIcon = searchEngineIcon "search.nixos.org" "1v1k4b4nv3dfcbd2h60hdm20p37qwy4xi1af8wdivw91qh376ahx";
  wikipediaIcon = searchEngineIcon "wikipedia.org" "0m2vy77y12yrakxk025hn8rjn1xinpjcb2zb94g7nzla15nhdcr2";
}
