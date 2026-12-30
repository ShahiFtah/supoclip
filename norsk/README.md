# SupoClip gratis på egen maskin

Lim inn en YouTube-lenke og få korte, stående klipp med teksting. Alt kjører lokalt med Whisper og Ollama, uten betalte API-nøkler.

## Første gang

1. Installer og start [Docker Desktop](https://www.docker.com/products/docker-desktop/) og [Ollama](https://ollama.com).
2. På GitHub: **Code → Download ZIP**. Pakk ut filen.
3. Åpne en terminal i den utpakkede mappen og kjør:

   **Windows (PowerShell)**

   ```powershell
   powershell -ExecutionPolicy Bypass -File norsk\oppsett.ps1
   ```

   **Mac eller Linux**

   ```bash
   bash norsk/oppsett.sh
   ```

4. Åpne <http://localhost:3107> og lag en konto. Den ligger på din egen maskin.

## Lage klipp

Lim inn YouTube-lenken og start jobben. Prøv først en video på 5–10 minutter. Du får opptil 10 klipp per video; endre `MAX_CLIPS` i `.env` for et annet tak.

## Starte og stoppe

Kjør kommandoene i SupoClip-mappen.

- Start: `docker compose up -d`
- Stopp: `docker compose stop`

Ikke bruk `docker compose down -v`. Det sletter kontoen og klippene.

## Hvis noe feiler

- **YouTube-lenken feiler:** YouTube blokkerer av og til nedlasting. Last opp videofilen i stedet.
- **Dårlige valg av klipp:** Prøv en større Ollama-modell. Hent den med `ollama pull`, endre `LLM` i `.env` og kjør `docker compose up -d`.
- **Unøyaktig teksting:** Sett `WHISPER_MODEL_SIZE=medium` i `.env` og kjør `docker compose up -d`. Det går saktere.
- **Andre feil:** Se `docker compose logs --tail=80`.

## Viktig

- Ikke last opp `.env` til GitHub. Den inneholder hemmelige nøkler.
- Klipp bare videoer du eier eller har lov til å bruke.
- [Lisensen](../LICENSE) tillater ikke-kommersiell bruk, og at enkeltpersoner tjener penger på egne kanaler. Bedrifter og kundeoppdrag krever skriftlig tillatelse.
