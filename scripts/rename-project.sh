#!/usr/bin/env bash
# Turns a fresh copy of template-spring-app into a named project. Run once, from the repository root:
#   bash scripts/rename-project.sh <artifact-id> <package-name>
# Example: bash scripts/rename-project.sh app-hevy-insights hevyinsights
#   -> artifactId app-hevy-insights, package io.github.nofortunateson.hevyinsights,
#      class HevyinsightsApplication, local database and user hevyinsights.
set -euo pipefail

ARTIFACT="${1:-}"
PKG="${2:-}"
BASE="io.github.nofortunateson"
BASE_DIR="io/github/nofortunateson"

if [[ ! "$ARTIFACT" =~ ^[a-z][a-z0-9-]*$ ]] || [[ ! "$PKG" =~ ^[a-z][a-z0-9]*$ ]]; then
    echo "usage: bash scripts/rename-project.sh <artifact-id: lower-case, digits, dashes> <package-name: lower-case, digits>" >&2
    exit 1
fi
if [[ ! -d "src/main/java/$BASE_DIR/template" ]]; then
    echo "error: run from the root of a fresh template copy (src/main/java/$BASE_DIR/template not found)" >&2
    exit 1
fi

CLASS="${PKG^}Application"

# Package and class names in sources, tests and the PIT configuration.
git mv "src/main/java/$BASE_DIR/template" "src/main/java/$BASE_DIR/$PKG"
git mv "src/test/java/$BASE_DIR/template" "src/test/java/$BASE_DIR/$PKG"
git mv "src/main/java/$BASE_DIR/$PKG/TemplateApplication.java" "src/main/java/$BASE_DIR/$PKG/$CLASS.java"
git mv "src/test/java/$BASE_DIR/$PKG/TemplateApplicationTests.java" "src/test/java/$BASE_DIR/$PKG/${CLASS}Tests.java"
grep -rl --include='*.java' "$BASE.template" src | xargs sed -i "s/$BASE\.template/$BASE.$PKG/g"
grep -rl --include='*.java' 'TemplateApplication' src | xargs sed -i "s/TemplateApplication/$CLASS/g"
sed -i "s/$BASE\.template/$BASE.$PKG/g; s/<artifactId>app-template<\/artifactId>/<artifactId>$ARTIFACT<\/artifactId>/; s/<name>app-template<\/name>/<name>$ARTIFACT<\/name>/; s/<description>.*<\/description>/<description>$ARTIFACT<\/description>/" pom.xml

# Application name and local database (one database and one user per project, see platform-infra).
sed -i "s/name: app-template/name: $ARTIFACT/; s/app_template/$PKG/g" src/main/resources/application.yaml

# Placeholders in the working documents.
sed -i "s/<project name>/$ARTIFACT/" CLAUDE.md
sed -i "s/<root package>/$BASE.$PKG/" CLAUDE.md
sed -i "s/<nome progetto>/$ARTIFACT/" docs/STATO.md

# A project README replaces the template README.
cat > README.md <<README
# $ARTIFACT
<Cosa fa il progetto, in una riga.>

Stato: \`docs/STATO.md\`. Regole per Claude Code: \`CLAUDE.md\`. Decisioni: \`docs/adr/\`. Creato da \`template-spring-app\`.

## Comandi
- Build e test: \`mvn verify\` (serve Docker per Testcontainers).
- Mutation testing: \`mvn -Pmutation test-compile org.pitest:pitest-maven:mutationCoverage\`.
- Avvio locale: \`mvn spring-boot:run\` dalla cartella del progetto (legge \`.env\` se esiste).
README

git rm -q scripts/rename-project.sh
echo "Renamed to $ARTIFACT ($BASE.$PKG, $CLASS). Next: fill the <...> placeholders in CLAUDE.md and docs/STATO.md,"
echo "run mvn verify, then apply the GitHub settings with platform-infra/scripts/configure-github-repo.sh."
