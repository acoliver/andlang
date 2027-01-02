//! Lowering rules of the ownership MIR pilot (`andlang oc`) added from
//! batch 25 on, grouped by rule in the modules below; each test names its
//! rule and the batch that added it. The earlier batches are in
//! `ownership_rules.rs`. In shadow: production admission is unchanged.

mod fixtures;

#[path = "ownership_batches/pin.rs"]
pub mod pin;

/// Name, program, language verdict with coverage, and function to inspect.
type Row = (&'static str, &'static str, pin::Pin, &'static str);

fn pins(rows: &[Row]) {
    let mut bad = Vec::new();
    for &(name, source, expected, func) in rows {
        if let Err(message) = pin::evaluate(name, source, expected, Some(func)) {
            bad.push(message);
        }
    }
    assert!(bad.is_empty(), "{} of {} rows differ:\n{}", bad.len(), rows.len(), bad.join("\n"));
}

#[path = "ownership_batches/calls.rs"]
mod calls;
#[path = "ownership_batches/enums.rs"]
mod enums;
#[path = "ownership_batches/exits.rs"]
mod exits;
#[path = "ownership_batches/handoffs.rs"]
mod handoffs;
#[path = "ownership_batches/jumps.rs"]
mod jumps;
#[path = "ownership_batches/loops.rs"]
mod loops;
#[path = "ownership_batches/loopvals.rs"]
mod loopvals;
#[path = "ownership_batches/mutrefs.rs"]
mod mutrefs;
#[path = "ownership_batches/mutviews.rs"]
mod mutviews;
#[path = "ownership_batches/params.rs"]
mod params;
#[path = "ownership_batches/patterns.rs"]
mod patterns;
#[path = "ownership_batches/rawptrs.rs"]
mod rawptrs;
#[path = "ownership_batches/scalars.rs"]
mod scalars;
#[path = "ownership_batches/scoped.rs"]
mod scoped;
#[path = "ownership_batches/slots.rs"]
mod slots;
#[path = "ownership_batches/sources.rs"]
mod sources;
#[path = "ownership_batches/sourceslots.rs"]
mod sourceslots;
#[path = "ownership_batches/staticres.rs"]
mod staticres;
#[path = "ownership_batches/statics.rs"]
mod statics;
#[path = "ownership_batches/text.rs"]
mod text;
#[path = "ownership_batches/textloops.rs"]
mod textloops;
#[path = "ownership_batches/views.rs"]
mod views;
