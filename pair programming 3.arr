use context url-file("https://raw.githubusercontent.com/neu-pdi/cs2000-public-resources/refs/heads/main/static/","cs2000.arr")

#A game designer draws dungeon maps as trees. Each place in a dungeon is a dead end, a treasure, a monster guarding the way to more of the dungeon beyond it, or a fork with a left and a right passage. A hero carries a pack of items, and the hero's power is the total power of the items in the pack.

#A hero beats any monster whose strength is less than or equal to the hero's power. A stronger monster blocks the way: the hero can't reach anything beyond it.

data Pack:
  | empty-pack
  | item(name :: String, power :: Number, rest :: Pack)
end

data Dungeon:
  | dead-end
  | treasure(coins :: Number)
  | monster(strength :: Number, beyond :: Dungeon)
  | fork(left :: Dungeon, right :: Dungeon)
end

hero-pack = item("sword", 5, item("shield", 3, item("lantern", 1, empty-pack)))

cave =
  fork(
    monster(4, fork(treasure(50), dead-end)),
    fork(treasure(10), monster(12, treasure(200))))

#part 1
fun pack-power(stuff :: Pack) -> Number:
  doc: "takes a pack and returns the total power of its items"
  
  cases (Pack) stuff:
    |empty-pack => 0
    |item(name, power, rest) => power + pack-power(rest)
  end
  
where:
  pack-power(hero-pack) is 9
  pack-power(empty-pack) is 0
  pack-power(item("stick", 1, empty-pack)) is 1
  
end


#part 2
fun all-coins(stuff :: Dungeon) -> Number:
  doc: "takes a dungeon and returns the total amount of coins in all the treasures whether or not a hero could reach it"
  
  cases (Dungeon) stuff:
    | dead-end => 0
    | monster(strength, beyond) => all-coins(beyond)
    | treasure(coins) => coins
    | fork(left, right) => all-coins(left) + all-coins(right)
  end
  
where:
  all-coins(cave) is 260
  all-coins(monster(5, dead-end)) is 0
  all-coins(treasure(15)) is 15 
end

#part 3
fun reachable-coins(stuff :: Dungeon, power :: Number) -> Number:
  doc: "takes a dungeon and a hero's power level and calcuates the amount of coins in treasures that the hero can reach"   
   
  cases (Dungeon) stuff:
    | dead-end => 0
    | monster(strength, beyond) => if strength <= power: reachable-coins(beyond, power) else: 0 end
      | treasure(coins) => coins
    | fork(left, right) => reachable-coins(left, power) + reachable-coins(right, power)
  end
  
where:
  reachable-coins(treasure(5), 0) is 5
  reachable-coins(cave, 3) is 10
  reachable-coins(cave, 9) is 60
  reachable-coins(cave, 20) is 260
end

#part 4
fun left-behind(stuff :: Dungeon, backpack :: Pack) -> Number:
  doc: "takes a dungeon and a pack and determines how many coins a hero carrying that pack can't reach"
  
  all-coins(stuff) - reachable-coins(stuff, pack-power(backpack))
  
where:
  left-behind(cave, hero-pack) is 200
  left-behind(cave, empty-pack) is 250
  left-behind(cave, item("dragon-spear", 15, empty-pack)) is 0
end

#part 5
fun best-trip(stuff :: Dungeon, power :: Number) -> Number:
  doc: "takes a dungeon and a hero's power and calculates the most amount of coins that hero can get in one trip"
  
  cases (Dungeon) stuff:
    |dead-end => 0
    |monster(strength, beyond) => if power >= strength: best-trip(beyond, power) else: 0 end
    |treasure(coins) => coins
    |fork(left, right) => num-max(best-trip(left, power), best-trip(right, power))
  end
  
where:
  best-trip(cave, 3) is 10
  best-trip(cave, 9) is 50
  best-trip(cave, 20) is 200
end