# Making old and new live together

Decide these points at step 5, and record them in an ADR.

## Routing

| Pattern | When |
| --- | --- |
| Proxy or gateway in front (strangler fig) | The slice has its own URLs or messages |
| Branch by abstraction, inside the legacy code | The slice is called from the inside. Extract an interface, then switch its implementation |
| Event interception | The legacy system publishes, or can publish, what happened |

The switch is a configuration, not a deployment, so that going back takes minutes.

## Anti-corruption layer

The new model never takes the shape of the old one. In the new project, the legacy system is a secondary adapter: a domain
port in business terms, and an implementation translating legacy structures. Codes, magic values and nullable columns stop
there.

## Data

Only one side writes a given piece of data at any time.

| Option | Cost |
| --- | --- |
| The new side reads the legacy database through an adapter | Simple to start, keeps the schema coupled. Give it an end date |
| The legacy side calls the new one for the slice's data | Requires changes in the legacy code |
| Migrate the data, then synchronize one way | Needs reconciliation and a cut-over plan |

Avoid two-way synchronization and double writes: differences appear silently.

## Going back

For each slice, write before the switch: the signal that triggers the rollback, who decides, the command, and what happens to
the data written meanwhile.
