// Rust twin of main.and: same algorithm, same operation order.
const MAX_DEPTH: i32 = 18;

enum Tree {
    Leaf,
    Node(Box<Tree>, Box<Tree>),
}

fn make(depth: i32) -> Tree {
    if depth == 0 {
        return Tree::Leaf;
    }
    Tree::Node(Box::new(make(depth - 1)), Box::new(make(depth - 1)))
}

fn check(t: &Tree) -> i64 {
    match t {
        Tree::Leaf => 1,
        Tree::Node(l, r) => 1 + check(l) + check(r),
    }
}

fn main() {
    let stretch = MAX_DEPTH + 1;
    println!("stretch tree of depth {}\t check: {}", stretch, check(&make(stretch)));
    let long_lived = make(MAX_DEPTH);
    let mut depth = 4;
    while depth <= MAX_DEPTH {
        let iterations = 1 << (MAX_DEPTH - depth + 4);
        let mut sum: i64 = 0;
        for _ in 0..iterations {
            sum += check(&make(depth));
        }
        println!("{}\t trees of depth {}\t check: {}", iterations, depth, sum);
        depth += 2;
    }
    println!("long lived tree of depth {}\t check: {}", MAX_DEPTH, check(&long_lived));
}
