# shelf.ada — the Archivist keeps yesterday on a shelf she can still read:
# string interpolation weaves the record, the archive keeps it.

fn main() {
    let shelf = ["letters", "maps", "seals"]
    let yesterday = archive(shelf)

    push(shelf, "coins")
    shelf[0] = "postcards"

    print("today: {shelf[0]}, {shelf[1]}, {shelf[2]}, {shelf[3]}")
    print("the whole shelf: {shelf}")
    print("the seal remembers {len(yesterday)} records, the shelf holds {len(shelf)}")
    print("yesterday keeps {yesterday[0]} where today keeps {shelf[0]}")

    for item, i in yesterday {
        print("  {i}. {item}")
    }
}
