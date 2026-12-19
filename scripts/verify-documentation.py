"""Validate the offline guides and all their local navigation/assets."""
from collections import Counter
import csv
from decimal import Decimal
from html.parser import HTMLParser
from pathlib import Path
import sys
from urllib.parse import unquote, urlsplit


class Guide(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = []
        self.links = []
        self.images = []
        self.external_dependencies = []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if "id" in attrs:
            self.ids.append(attrs["id"])
        if tag == "a" and "href" in attrs:
            self.links.append(attrs["href"])
        if tag == "img":
            if attrs.get("id") == "captureZoomImage":
                assert "src" not in attrs, "La visionneuse charge seulement la capture choisie"
                return
            self.images.append(attrs.get("src", ""))
            assert attrs.get("alt"), "Image sans description"
        if tag in ("script", "link", "iframe"):
            source = attrs.get("src") or attrs.get("href") or ""
            if urlsplit(source).scheme in ("http", "https"):
                self.external_dependencies.append(source)


def verify(directory):
    names = ["administrateur", "comptable", "proprietaire", "utilisateur", "resido"]
    image_count = 0
    for name in names:
        path = directory / f"guide-{name}.html"
        source = path.read_text(encoding="utf-8")
        assert "{{" not in source, f"Placeholder non remplace dans {path}"
        assert source.lower().startswith("<!doctype html>"), f"Doctype absent : {path}"
        assert '<html lang="fr">' in source, f"Langue absente : {path}"
        guide = Guide()
        guide.feed(source)
        duplicates = [key for key, count in Counter(guide.ids).items() if count > 1]
        assert not duplicates, f"Identifiants dupliques dans {path}: {duplicates}"
        assert not guide.external_dependencies, f"Dependances reseau : {guide.external_dependencies}"
        for control in ("docTheme", "docThemeState", "docSearch", "clearSearch", "railNav", "captureZoom", "captureZoomImage", "zoom-size", "zoom-close"):
            assert control in guide.ids, f"Controle absent dans {path}: {control}"
        assert 'role="switch"' in source, f"Interrupteur de theme absent : {path}"
        assert source.index('<aside class="rail">') < source.index('id="docTheme"') < source.index('</aside>'), f"Interrupteur hors du menu gauche : {path}"
        assert 'id="captureTheme"' not in source and 'data-captures=' not in source, f"Captures independantes du theme : {path}"
        assert '<a class="capture-link' not in source, f"Capture ouvrant une autre page : {path}"
        if name != "proprietaire":
            assert "exemples-paiements" in guide.ids, f"Exemples pratiques absents : {path}"
            assert 'exemples/releve-demonstration.csv' in guide.links, f"Releve fictif inaccessible : {path}"
        for link in guide.links + guide.images:
            url = urlsplit(link)
            if url.scheme or url.netloc:
                continue
            if url.path:
                target = path.parent / unquote(url.path)
                assert target.is_file(), f"Fichier absent dans {path.name}: {link}"
            elif url.fragment:
                assert unquote(url.fragment) in guide.ids, f"Ancre absente dans {path.name}: {link}"
        for image in guide.images:
            assert image.startswith("captures/documentation/"), f"Ancienne capture dans {path.name}: {image}"
            counterpart = image.replace("-clair.png", "-sombre.png") if "-clair.png" in image else image.replace("-sombre.png", "-clair.png")
            assert counterpart in guide.images, f"Variante manquante : {image}"
        image_count += len(guide.images)
        print(f"OK {path.name}: {len(guide.ids)} ancres, {len(guide.images)} images, aucun lien local casse")
    with (directory / 'exemples/releve-demonstration.csv').open(encoding='utf-8-sig', newline='') as stream:
        rows = list(csv.DictReader(stream, delimiter=';'))
    amounts = [Decimal(row['Montant'].replace(',', '.')) for row in rows]
    assert amounts == [Decimal('150'), Decimal('300'), Decimal('-240'), Decimal('-12')], "Releve fictif incoherent"
    assert Decimal('2000') + sum(amounts) == Decimal('2198'), "Solde de demonstration incorrect"
    print('OK: releve fictif de 4 lignes, solde final 2 198 EUR')
    print(f"OK: {len(names)} guides autonomes hors connexion, {image_count} references de captures")


if __name__ == "__main__":
    verify(Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1] / "docs" / "guide-utilisation")
