#!/usr/bin/env python3
"""
Balatro Jokergram Run Summarizer
Displays a colorful, compact summary of a game run from JSON logs.
"""

import argparse
import json
import sys
from pathlib import Path

try:
    from rich.console import Console
    from rich.text import Text
    RICH_AVAILABLE = True
except ImportError:
    RICH_AVAILABLE = False
    print("Warning: 'rich' library not found. Install with: pip install rich", file=sys.stderr)
    print("Falling back to plain text output.\n", file=sys.stderr)


def main():
    parser = argparse.ArgumentParser(
        description="Summarize a Balatro game run from JSON log"
    )
    parser.add_argument(
        "json_file",
        type=Path,
        help="Path to the JSON log file"
    )
    parser.add_argument(
        "--no-color",
        action="store_true",
        help="Disable colored output"
    )

    args = parser.parse_args()

    if not args.json_file.exists():
        print(f"Error: File not found: {args.json_file}", file=sys.stderr)
        sys.exit(1)

    with open(args.json_file, 'r') as f:
        run_data = json.load(f)

    console = Console() if RICH_AVAILABLE and not args.no_color else None
    summarize_run(run_data, console)


def summarize_run(run_data, console=None):
    """Display a compact summary of the run."""
    # Header
    output(console, f"═══ {run_data['name']} ═══", style="bold cyan")
    output(console, f"Seed: {run_data['seed']}  |  Ante: {run_data['ante_reached']}  |  High Score: {run_data['high_score']:,}", style="cyan")
    output(console, "")

    # Process each ante
    for ante_num, ante in enumerate(run_data.get('antes', []), start=1):
        output(console, f"━━━ Ante {ante_num} ━━━", style="bold yellow")

        # Process phases in order (shop → blind → shop → blind → shop → blind)
        for phase in ante.get('phases', []):
            phase_type = phase.get('type')

            if phase_type == 'blind':
                summarize_blind(phase, console)
            elif phase_type == 'shop':
                shop_events = phase.get('events', [])
                if shop_events:
                    summarize_shop(shop_events, console)

            # Show joker events if any
            joker_events = phase.get('joker_events', [])
            if joker_events:
                summarize_joker_events(joker_events, console)

        output(console, "")


def summarize_blind(blind, console=None):
    """Summarize a single blind on one line."""
    blind_name = format_blind_name(blind['blind'])
    blind_key = blind['blind']
    hands = blind.get('hands', [])
    num_hands = len(hands)

    if not hands:
        output(console, f"  {blind_name}: No hands played", style="dim")
        return

    # Get jokers if any
    final_hand = hands[-1]
    jokers = final_hand.get('jokers', [])
    joker_str = ""
    if jokers:
        joker_names = [format_joker_name(j.get('k', '?')) for j in jokers]
        joker_str = f" [{', '.join(joker_names)}]"

    # Color based on blind type
    if blind_key == 'bl_small':
        style = "white"
    elif blind_key == 'bl_big':
        style = "blue"
    else:  # boss blinds
        style = "red"

    output(
        console,
        f"  {blind_name}: {num_hands} hand{'s' if num_hands != 1 else ''}{joker_str}",
        style=style
    )


def summarize_shop(shop_events, console=None):
    """Summarize shop events on one line."""
    purchases = []
    sales = []
    rerolls = 0

    for event in shop_events:
        action = event.get('action')
        if action == 'purchase':
            card_type = event.get('card_type', '?')
            card = event.get('card', {})
            card_name = format_card_name(card, card_type)
            cost = event.get('cost', 0)
            purchases.append(f"{card_name} (${cost})")
        elif action == 'sell':
            card_type = event.get('card_type', '?')
            card = event.get('card', {})
            card_name = format_card_name(card, card_type)
            value = event.get('value', 0)
            sales.append(f"{card_name} (${value})")
        elif action == 'reroll':
            rerolls += 1

    parts = []
    if purchases:
        parts.append(f"Bought: {', '.join(purchases)}")
    if sales:
        parts.append(f"Sold: {', '.join(sales)}")
    if rerolls:
        parts.append(f"Rerolls: {rerolls}")

    if parts:
        output(console, f"  🛒 Shop: {' | '.join(parts)}", style="magenta")


def summarize_joker_events(joker_events, console=None):
    """Summarize joker additions and removals."""
    additions = []
    removals = []

    for event in joker_events:
        action = event.get('action')
        card = event.get('card', {})
        joker_name = format_joker_name(card.get('k', '?'))

        if action == 'added':
            additions.append(joker_name)
        elif action == 'removed':
            removals.append(joker_name)

    parts = []
    if additions:
        parts.append(f"+{', '.join(additions)}")
    if removals:
        parts.append(f"-{', '.join(removals)}")

    if parts:
        output(console, f"    🃏 Jokers: {' | '.join(parts)}", style="green")


def format_blind_name(blind_key):
    """Convert blind key to readable name."""
    blind_names = {
        'bl_small': 'Small Blind',
        'bl_big': 'Big Blind',
        'bl_hook': 'The Hook',
        'bl_wall': 'The Wall',
        'bl_wheel': 'The Wheel',
        'bl_arm': 'The Arm',
        'bl_club': 'The Club',
        'bl_fish': 'The Fish',
        'bl_psychic': 'The Psychic',
        'bl_goad': 'The Goad',
        'bl_water': 'The Water',
        'bl_window': 'The Window',
        'bl_manacle': 'The Manacle',
        'bl_eye': 'The Eye',
        'bl_mouth': 'The Mouth',
        'bl_plant': 'The Plant',
        'bl_serpent': 'The Serpent',
        'bl_pillar': 'The Pillar',
        'bl_needle': 'The Needle',
        'bl_head': 'The Head',
        'bl_tooth': 'The Tooth',
        'bl_flint': 'The Flint',
        'bl_mark': 'The Mark',
        'bl_final_leaf': 'Verdant Leaf',
        'bl_final_vessel': 'Violet Vessel',
        'bl_final_acorn': 'Amber Acorn',
        'bl_final_heart': 'Crimson Heart',
        'bl_final_bell': 'Cerulean Bell',
    }
    return blind_names.get(blind_key, blind_key)


def format_joker_name(joker_key):
    """Convert joker key to readable name."""
    # Remove 'j_' prefix
    name = joker_key.replace('j_', '')
    # Capitalize each word
    return name.replace('_', ' ').title()


def format_card_name(card, card_type):
    """Format card name based on type and key."""
    if not card or 'k' not in card:
        return card_type.title()

    key = card['k']

    # Remove prefixes
    if key.startswith('j_'):
        name = key[2:]
    elif key.startswith('c_'):  # consumables (planet, tarot, spectral)
        name = key[2:]
    elif key.startswith('v_'):  # vouchers
        name = key[2:]
    elif key.startswith('p_'):  # boosters
        name = key[2:]
    else:
        name = key

    # Capitalize
    return name.replace('_', ' ').title()


def output(console, text, style=None):
    """Output text with optional color styling."""
    if console:
        console.print(text, style=style)
    else:
        print(text)


if __name__ == "__main__":
    main()
