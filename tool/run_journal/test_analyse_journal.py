"""Tests des calculs de analyse_journal.py : python -m unittest discover tool/run_journal"""

import json
import os
import re
import sys
import tempfile
import unittest
import zipfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import analyse_journal as aj  # noqa: E402


def ligne(seq, type_, act=1, node="node_0_0", run="r1", **champs):
    e = {"seq": seq, "t": "2026-12-10T10:00:00", "run": run, "act": act,
         "level": 1, "node": node, "type": type_}
    e.update(champs)
    return json.dumps(e)


def rencontre(seq, act, node, node_type, ennemis, **champs):
    base = dict(nodeType=node_type, enemyLevel=1, hpMultiplier=1.0,
                damageMultiplier=1.0, maxEnemies=len(ennemis),
                budget={"finalBudget": 40, "powerRatio": 1.0},
                enemies=ennemis, price=30)
    base.update(champs)
    return ligne(seq, "encounter", act=act, node=node, **base)


def fin(seq, act, node, **champs):
    base = dict(outcome="victory", turns=2, heroTurns=2, enemyTurns=1,
                hpStart=80, hpEnd=70, maxHp=80, hpLost=10, healed=0,
                enemyActed=True, enemyHpStart=20, heroDealt=20, enemyRaw=12,
                absorbed=2, rewards=None)
    base.update(champs)
    return ligne(seq, "combat_end", act=act, node=node, **base)


def tour_ennemi(seq, act, node, bruts, autre=0, **champs):
    acteurs = [{"actor": "hero", "id": "paladin", "raw": 0}]
    acteurs += [{"actor": "rat", "id": f"e{i}", "raw": r} for i, r in enumerate(bruts)]
    return ligne(seq, "turn_end", act=act, node=node, side="enemies", turn=1,
                 actors=acteurs, other={"raw": autre, "dealt": 0, "absorbed": 0}, **champs)


class LectureDesLignes(unittest.TestCase):
    def test_ignore_la_derniere_ligne_tronquee(self):
        texte = ligne(1, "run_start") + "\n" + ligne(2, "run_end")[:20]
        self.assertEqual([e["seq"] for e in aj.lire_lignes(texte)], [1])

    def test_lit_la_console_avec_ou_sans_emplacement(self):
        texte = ("[journal] " + ligne(1, "run_start") + "\n"
                 "js_primitives.dart:28 [journal] " + ligne(2, "run_end") + "\n"
                 "autre chose\n")
        self.assertEqual([e["seq"] for e in aj.lire_lignes(texte)], [1, 2])


class Collecte(unittest.TestCase):
    def test_fusionne_et_dedoublonne_par_run_et_numero(self):
        with tempfile.TemporaryDirectory() as d:
            a = os.path.join(d, "run_a.jsonl")
            with open(a, "w", encoding="utf-8") as f:
                f.write(ligne(2, "encounter") + "\n" + ligne(1, "run_start") + "\n")
            z = os.path.join(d, "export.zip")
            with zipfile.ZipFile(z, "w") as zf:
                zf.writestr("run_a.jsonl", ligne(1, "run_start") + "\n" + ligne(3, "run_end"))
                zf.writestr("run_b.jsonl", ligne(1, "run_start", run="r2"))
            runs = aj.collecter([a, z])
        self.assertEqual(sorted(runs), ["r1", "r2"])
        self.assertEqual([e["seq"] for e in runs["r1"]], [1, 2, 3])

    def test_un_dossier_lit_ses_journaux(self):
        with tempfile.TemporaryDirectory() as d:
            with open(os.path.join(d, "run_x.jsonl"), "w", encoding="utf-8") as f:
                f.write(ligne(1, "run_start"))
            with open(os.path.join(d, "notes.md"), "w", encoding="utf-8") as f:
                f.write("pas un journal")
            self.assertEqual(list(aj.collecter([d])), ["r1"])


class Combats(unittest.TestCase):
    def evenements(self, *lignes):
        return aj.lire_lignes("\n".join(lignes))

    def test_rattache_tours_et_fin_a_la_rencontre(self):
        ev = self.evenements(
            rencontre(1, 1, "n1", "combat", [{"id": "rat", "tier": 1, "hp": 10, "damage": 3}]),
            tour_ennemi(2, 1, "n1", [3]),
            fin(3, 1, "n1"),
            rencontre(4, 1, "n2", "elite", [{"id": "rat", "tier": 1, "hp": 12, "damage": 4},
                                           {"id": "rat", "tier": 1, "hp": 12, "damage": 4}]),
            tour_ennemi(5, 1, "n2", [4, 4], autre=2),
            tour_ennemi(6, 1, "n2", [5, 4]),
            fin(7, 1, "n2", outcome="defeat"),
        )
        c1, c2 = aj.combats_de(ev)
        self.assertEqual((c1.node_type, c1.outcome, c1.pic_brut), ("combat", "victory", 3))
        self.assertEqual((c2.node_type, c2.outcome, c2.pic_brut), ("elite", "defeat", 10))
        self.assertEqual(len(c2.ennemis), 2)

    def test_le_pic_du_journal_prime_sur_le_calcul(self):
        ev = self.evenements(
            rencontre(1, 1, "n1", "combat", [{"id": "rat", "tier": 1, "hp": 10, "damage": 3}]),
            tour_ennemi(2, 1, "n1", [3]),
            fin(3, 1, "n1", peakRaw=9),
        )
        self.assertEqual(aj.combats_de(ev)[0].pic_brut, 9)

    def test_le_feu_et_le_poison_du_heros_restent_hors_du_pic(self):
        ev = self.evenements(
            rencontre(1, 1, "n1", "combat", [{"id": "rat", "tier": 1, "hp": 10, "damage": 3}]),
            tour_ennemi(2, 1, "n1", [4], autre=14, ownStatusRaw=12),
            tour_ennemi(3, 1, "n1", [5], ownStatusRaw=0),
        )
        self.assertEqual(aj.combats_de(ev)[0].pic_brut, 6)

    def test_un_combat_sans_fin_reste_en_cours(self):
        ev = self.evenements(
            rencontre(1, 2, "n1", "boss", [{"id": "rat", "tier": 1, "hp": 10, "damage": 3}]))
        (c,) = aj.combats_de(ev)
        self.assertIsNone(c.outcome)
        self.assertEqual(c.act, aj.Acte(2))

    def test_lit_le_format_de_la_vague_7(self):
        ev = self.evenements(ligne(
            1, "encounter", act=3, node="n1", nodeType="elite", m=1.4, reward=60.0, places=2,
            enemies=[{"id": "orc", "tier": 2, "hp": 90, "damage": 9, "m": 1.2, "k": 1,
                      "champion": True, "xp": 40, "gold": 12}]))
        (c,) = aj.combats_de(ev)
        self.assertEqual(c.format, aj.FORMAT_VAGUE_7)
        self.assertEqual((c.m_acte, c.recompense, c.places), (1.4, 60.0, 2))

    def test_un_boss_sans_tier_ecrit_un_tiret(self):
        ev = self.evenements(rencontre(
            1, 1, "n1", "boss", [{"id": "mere", "tier": None, "hp": 100, "damage": 8}]))
        (c,) = aj.combats_de(ev)
        colonnes = aj._cellule_ennemis(c, {"mere": "Mère"})
        self.assertEqual((colonnes[0], colonnes[1]), ("Mère", "—"))

    def test_lit_le_format_d_avant_la_vague_7(self):
        ev = self.evenements(
            rencontre(1, 1, "n1", "combat", [{"id": "rat", "tier": 1, "hp": 10, "damage": 3}]))
        (c,) = aj.combats_de(ev)
        self.assertEqual(c.format, aj.FORMAT_AVANT)
        self.assertEqual(c.places, 1)

    def rencontre_biomes(self, *ennemis, **champs):
        """Un combat au format des biomes : `level` y reste le niveau du héros."""
        base = dict(nodeType="combat", biome="graveyard", location="forest", loop=2, loopPlace=3,
                    actLevel=4, reward=60.0, places=2,
                    enemies=[{"hp": 90, "damage": 9, "m": 1.2, "k": 1, "champion": False,
                              "xp": 40, "gold": 12, **en} for en in ennemis])
        base.update(champs)
        (c,) = aj.combats_de(self.evenements(ligne(1, "encounter", act=8, node="n1", **base)))
        return c

    def test_lit_le_format_des_biomes(self):
        c = self.rencontre_biomes({"id": "orc", "tier": 2, "drawnTier": 3})
        self.assertEqual(c.format, aj.FORMAT_BIOMES)
        self.assertEqual((c.level, c.niveau_acte, c.boucle, c.place), (1, 4, 2, 3))
        self.assertEqual((c.recompense, c.places), (60.0, 2))
        self.assertIsNone(c.m_acte)

    def test_la_finale_n_a_pas_de_place(self):
        c = self.rencontre_biomes({"id": "orc", "tier": 2, "drawnTier": 3},
                                  loop=1, loopPlace=None, actLevel=5)
        self.assertEqual(aj._acte_de(c), "5 (boucle 1, finale)")

    def test_le_format_des_biomes_se_reconnait_a_une_cle_nulle(self):
        c = self.rencontre_biomes({"id": "orc", "tier": 2, "drawnTier": 3},
                                  loop=None, loopPlace=None, actLevel=None)
        self.assertEqual(c.format, aj.FORMAT_BIOMES)
        self.assertEqual(aj._acte_de(c), "—")

    def test_un_promu_montre_ses_deux_tiers(self):
        c = self.rencontre_biomes({"id": "rat", "tier": 1, "drawnTier": 3},
                                  {"id": "rat", "tier": 1, "drawnTier": 3},
                                  {"id": "rat", "tier": 1, "drawnTier": 4},
                                  {"id": "orc", "tier": 3, "drawnTier": 3},
                                  {"id": "mere", "tier": None, "drawnTier": None})
        colonnes = aj._cellule_ennemis(c, {"rat": "Rat"})
        self.assertEqual(colonnes[0], "Rat ×2<br>Rat<br>orc<br>mere")
        self.assertEqual(colonnes[1], "1 → 3<br>1 → 4<br>3<br>—")


class StatsParActe(unittest.TestCase):
    def test_moyennes_par_ennemi_et_par_combat(self):
        ev = aj.lire_lignes("\n".join([
            rencontre(1, 1, "n1", "combat", [{"id": "a", "tier": 1, "hp": 10, "damage": 2}]),
            fin(2, 1, "n1"),
            rencontre(3, 1, "n2", "combat", [{"id": "a", "tier": 1, "hp": 20, "damage": 4},
                                            {"id": "b", "tier": 1, "hp": 30, "damage": 6}]),
            fin(4, 1, "n2"),
            rencontre(5, 2, "n3", "elite", [{"id": "a", "tier": 1, "hp": 50, "damage": 8}]),
        ]))
        s = aj.stats_par_acte(aj.combats_de(ev))
        self.assertEqual(s[aj.Acte(1)]["combat"]["pv"], 20)        # (10 + 20 + 30) / 3 ennemis
        self.assertEqual(s[aj.Acte(1)]["combat"]["degats"], 4)
        self.assertEqual(s[aj.Acte(1)]["combat"]["ennemis"], 1.5)  # 3 ennemis / 2 combats
        self.assertEqual((s[aj.Acte(1)]["combat"]["min"], s[aj.Acte(1)]["combat"]["max"]), (1, 2))
        self.assertEqual(s[aj.Acte(2)]["elite"]["combats"], 1)
        self.assertNotIn("boss", s[aj.Acte(1)])

    def test_la_finale_se_separe_de_l_acte_de_meme_numero(self):
        ici = dict(biome="b", location="b", actLevel=5)
        ennemi = [{"id": "a", "tier": 1, "hp": 10, "damage": 2}]
        ev = aj.lire_lignes("\n".join([
            ligne(1, "act_end", act=5, criteria=[]),
            ligne(2, "choice", act=5, kind="loop", taken=["enter"]),
            ligne(3, "economy", act=6, source="map", resource="hp", delta=4),
            rencontre(4, 6, "n1", "combat", ennemi, loop=1, loopPlace=None, **ici),
            fin(5, 6, "n1"),
            ligne(6, "act_end", act=6, criteria=[]),
            rencontre(7, 6, "n1", "combat", ennemi * 2, loop=2, loopPlace=1, **ici),
            ligne(8, "act_end", act=6, criteria=[]),
        ]))
        finale, ordinaire = aj.Acte(6, True), aj.Acte(6)
        s = aj.stats_par_acte(aj.combats_de(ev))
        self.assertEqual(s[finale]["combat"]["ennemis"], 1)
        self.assertEqual(s[ordinaire]["combat"]["ennemis"], 2)
        self.assertEqual(aj.actes_de(ev), [aj.Acte(5)] * 2 + [finale] * 4 + [ordinaire] * 2)
        self.assertEqual(list(aj.pv_hors_combat(ev)), [finale])

    def test_une_rencontre_sans_boucle_n_est_pas_la_finale(self):
        ev = aj.lire_lignes(rencontre(1, 6, "n1", "combat", [], loop=None, loopPlace=None))
        self.assertEqual(aj.combats_de(ev)[0].act, aj.Acte(6))


class PvHorsCombat(unittest.TestCase):
    def pv(self, seq, act, source, delta, max_delta=0):
        return json.loads(ligne(seq, "economy", act=act, source=source, resource="hp",
                                delta=delta, balance=50, maxDelta=max_delta, maxHp=100))

    def test_cumule_par_acte_et_par_source(self):
        evenements = [self.pv(1, 1, "rest", 30), self.pv(2, 1, "event", -10),
                      self.pv(3, 1, "event", 15, max_delta=-12), self.pv(4, 2, "map", 0, max_delta=10),
                      json.loads(ligne(5, "economy", source="shop", resource="gold", delta=-30))]
        bilan = aj.pv_hors_combat(evenements)
        self.assertEqual(bilan[aj.Acte(1)]["rest"], {"rendus": 30, "perdus": 0, "max": 0})
        self.assertEqual(bilan[aj.Acte(1)]["event"], {"rendus": 15, "perdus": 10, "max": -12})
        self.assertEqual(bilan[aj.Acte(2)], {"map": {"rendus": 0, "perdus": 0, "max": 10}})

    def test_une_run_sans_ligne_de_pv_ne_donne_rien(self):
        self.assertEqual(aj.pv_hors_combat([json.loads(ligne(1, "run_start"))]), {})

    def test_la_ligne_de_l_acte_nomme_les_sources(self):
        page = aj.ligne_pv_hors_combat({"rest": {"rendus": 30, "perdus": 0, "max": 0},
                                        "event": {"rendus": 0, "perdus": 10, "max": -12}})
        texte = re.sub(r"<[^>]+>", "", page)
        self.assertIn("repos : +30 PV", texte)
        self.assertIn("événement : −10 PV, −12 PV max", texte)


class Verdicts(unittest.TestCase):
    CIBLES = {
        "criteria": {
            "wear": {"combat": {"min": 0.05, "max": 0.15}, "margin": 0.03},
            "combat_turns": {"elite": {"min": 3, "max": 6, "alert": True}, "margin": 0.5},
        },
        "acts": {"1": {"wear": {"combat": {"max": 0.15}, "margin": 0.03}}},
        "classes": {"mage": {"criteria": {"wear": {"combat": {"max": 0.5}, "margin": 0.1}}}},
    }

    def v(self, critere, cellule, valeur, acte=3, classe=None):
        return aj.verdict(self.CIBLES, critere, cellule, valeur, acte, classe)

    def test_dans_la_cible_a_la_limite_hors_cible(self):
        self.assertEqual(self.v("wear", "combat", 0.10), "in")
        self.assertEqual(self.v("wear", "combat", 0.17), "edge")
        self.assertEqual(self.v("wear", "combat", 0.20), "out")

    def test_alerte_et_absences(self):
        self.assertEqual(self.v("combat_turns", "elite", 1), "alert")
        self.assertIsNone(self.v("wear", "elite", 0.1))
        self.assertIsNone(self.v("wear", "combat", None))

    def test_la_surcharge_d_acte_remplace_l_entree(self):
        self.assertEqual(self.v("wear", "combat", 0.0, acte=1), "in")

    def test_la_classe_passe_avant_la_base(self):
        self.assertEqual(self.v("wear", "combat", 0.4, classe="mage"), "in")


class Rapport(unittest.TestCase):
    def test_produit_une_page_avec_les_actes_et_les_graphiques(self):
        texte = "\n".join([
            ligne(1, "run_start", hero="mage", passive="channeling", version="0.6.8",
                  hp=60, maxHp=60, gold=50),
            rencontre(2, 1, "n1", "combat", [{"id": "rat", "tier": 1, "hp": 10, "damage": 3}]),
            fin(3, 1, "n1"),
            ligne(4, "run_end", cause="death"),
        ])
        runs = {"r1": aj.lire_lignes(texte)}
        page = aj.rendre_page(runs, cibles=None, noms={"rat": "Rat"})
        self.assertIn("Acte 1", page)
        self.assertIn("Rat", page)
        self.assertEqual(page.count("<svg"), 2)

    def test_une_run_gagnee_dit_son_score(self):
        gagnee = json.loads(ligne(9, "run_end", act=6, cause="won",
                                  score={"total": 1525, "lines": []}, stats={"turns": 40}))
        self.assertEqual(aj._fin_de(gagnee), f"gagnée à l'acte 6, {aj.nombre(1525, 0)} points")
        self.assertEqual(aj._fin_de(json.loads(ligne(9, "run_end", cause="death"))), "mort à l'acte 1")


if __name__ == "__main__":
    unittest.main()
