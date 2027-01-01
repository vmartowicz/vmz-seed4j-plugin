# Asciidoctor setup

Base: the `jqassistant` module of `seed4j-cli` 1.1.0. In `pom.xml`, it runs `asciidoctor-maven-plugin` in the `verify` phase
(execution `html`) and writes the HTML to `target/generated-docs/`.

## Fail on a broken include

Add to the `configuration` of the plugin, in `pluginManagement`:

```xml
<logHandler>
  <failIf>
    <severity>WARN</severity>
  </failIf>
</logHandler>
```

## Client PDF

In a profile, so that the local `verify` stays fast. Look up the latest version of `asciidoctorj-pdf` compatible with the
project's plugin version, and set it as a property.

```xml
<profile>
  <id>client-documentation</id>
  <build>
    <plugins>
      <plugin>
        <groupId>org.asciidoctor</groupId>
        <artifactId>asciidoctor-maven-plugin</artifactId>
        <executions>
          <execution>
            <id>client-pdf</id>
            <phase>verify</phase>
            <goals>
              <goal>process-asciidoc</goal>
            </goals>
            <configuration>
              <backend>pdf</backend>
              <sourceDocumentName>client.adoc</sourceDocumentName>
              <outputDirectory>${project.build.directory}/client-documentation</outputDirectory>
            </configuration>
          </execution>
        </executions>
        <dependencies>
          <dependency>
            <groupId>org.asciidoctor</groupId>
            <artifactId>asciidoctorj-pdf</artifactId>
            <version>${asciidoctorj-pdf.version}</version>
          </dependency>
        </dependencies>
      </plugin>
    </plugins>
  </build>
</profile>
```

## Diagrams

Add the `asciidoctorj-diagram` dependency to the plugin and require the `asciidoctor-diagram` extension
(`<requires><require>asciidoctor-diagram</require></requires>`). PlantUML runs in the JVM; Mermaid needs an external
command in the CI image.

## jQAssistant results

The module adds the jQAssistant extension for Asciidoctor and passes it the report path: a team document can include the
result of a rule. The generated `.jqassistant.yml` sets `continue-on-failure: true`, so a violation does not stop the build.
Keep it that way and let `HexagonalArchTest` block: the jMolecules plugin used by Seed4J 2.4.0 is a milestone version.

## In the pipeline

| When | Command | Result |
| --- | --- | --- |
| Each merge | `node scripts/traceability.mjs && ./mvnw clean verify` | Team HTML |
| Each version tag | `node scripts/traceability.mjs && ./mvnw clean verify -Pclient-documentation` | Client PDF, kept with the release |

GitHub does not render AsciiDoc includes: the reference is the document produced by the pipeline.
