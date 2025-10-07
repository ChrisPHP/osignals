package main

import "core:fmt"
import "core:mem"
import osignals "osignals"

HealthStruct :: struct {
    health: int,
    max: int,
    damage_taken: int
}

Player :: struct {
    health: int,
    max: int,

    health_changed: osignals.Signal(HealthStruct)
}


player_init :: proc(p: ^Player) {
    p.health = 100
    p.max = 100

    osignals.signal_init(&p.health_changed)
}

player_destroy :: proc(p: ^Player) {
    osignals.signal_destroy(&p.health_changed)
}

player_take_damage :: proc(p: ^Player, amount: int) {
    old_health := p.health
    p.health = max(0, p.health - amount)

    data := HealthStruct{
        health = p.health,
        max = p.max,
        damage_taken = amount,
    }

    osignals.signal_emit(&p.health_changed, data)
}

player_health_updated :: proc(data: HealthStruct) {
    fmt.println("Current health: ", data.health)
    fmt.println("Damage Taken: ", data.damage_taken)
}


main :: proc() {
    tracking_allocator: mem.Tracking_Allocator
    mem.tracking_allocator_init(&tracking_allocator, context.allocator)
    defer mem.tracking_allocator_destroy(&tracking_allocator)
    context.allocator = mem.tracking_allocator(&tracking_allocator)
    defer {
        fmt.printfln("MEMORY SUMMARY")
        for _, leak in tracking_allocator.allocation_map {
            fmt.printfln(" %v leaked %m", leak.location, leak.size)
        }
        for bad_free in tracking_allocator.bad_free_array {
            fmt.printfln(" %v allocation %p was freed badly", bad_free.location, bad_free.memory)
        }
    }

    player: Player
    player_init(&player)
    defer player_destroy(&player)

    osignals.signal_connect(&player.health_changed, player_health_updated)

    player_take_damage(&player, 10)

    player_take_damage(&player, 20)
}
