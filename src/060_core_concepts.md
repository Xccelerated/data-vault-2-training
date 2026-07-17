# Data Vault Core Concepts

- **Hubs**: The list of unique business keys for a core concept - the anchor everything else attaches to
- **Links**: The relationships (always many-to-many) between hubs
- **Satellites**: The descriptive, historized detail hanging off a hub or a link
- **Hash Keys & Business Keys**: How we identify and join everything, without coordinating sequence numbers across sources
- **Loading Patterns**: Insert-only, source-independent, parallel loading
- **PIT & Bridge Tables**: Business Vault structures that make querying the raw vault fast and simple
- **Raw Vault vs Business Vault**: What's allowed to have business logic, and what isn't
- **Advanced Link Patterns**: Same-as links, hierarchical links, and effectivity satellites

We'll build all of this against the `webshop` schema explored in the last chapter.
