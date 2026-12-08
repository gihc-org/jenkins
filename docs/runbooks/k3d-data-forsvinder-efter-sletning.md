# k3d-data forsvinder efter sletning

**Symptom:** Data, PVC-indhold eller Jenkins-historik er væk efter sletning af
en k3d-klynge.

**Relevant teori:** [k3s og k3d](../teori/k3s-og-k3d.md)

## Første kontrol

Undersøg, om data ligger i node-containerens filsystem eller i en konfigureret
volume:

```bash
k3d cluster list
docker volume ls
```

## Årsag

k3d-klyngens standarddiske hører til node-containerne. Sletter man klyngen,
forsvinder data, som ikke er lagt på en eksplicit volume eller et eksternt lager.

## Afhjælpning og forebyggelse

- Bevar klyngen, indtil data er sikkerhedskopieret.
- Brug eksplicitte volumes eller et eksternt lager til persistente data.
- Test gendannelse i en ny klynge, før den gamle slettes.

## Verificér

Gendan data i en ny klynge fra den valgte backup eller det eksterne lager.

## Eskalering

Hvis data kun fandtes i den slettede klynge, må de betragtes som tabt. Stop med
flere sletteoperationer, og undersøg eventuelle host-volumes, før nye ændringer
foretages.
