package main

import "base:intrinsics"
import "core:fmt"
import "core:math"
import "core:mem"
import "core:os"
import "core:slice"
import "core:strings"
import "core:time"

chars:=[]u8{'#','.','|','-','F','7','L','J','u','r','d','l'}

Direction::enum{Up,Right,Down,Left}
Directions::bit_set[Direction]

directions::proc(c:u8)->Directions{
   switch c{
      case '#': return {}
      case '.': return {.Up,.Right,.Down,.Left}
      case '|': return {.Up,.Down}
      case '-': return {.Right,.Left}
      case 'F': return {.Right,.Down}
      case '7': return {.Down,.Left}
      case 'L': return {.Up,.Right}
      case 'J': return {.Up,.Left}
      case 'u': return {.Right,.Down,.Left}
      case 'r': return {.Up,.Down,.Left}
      case 'd': return {.Up,.Right,.Left}
      case 'l': return {.Up,.Right,.Down}
      case: return {}
   }
}

input_directions::proc(input:[][]u8,x,y:int)->Directions{
   Y:=len(input)
   X:=len(input[0])
   if 0<=y&&y<Y&&0<=x&&x<X{
      return directions(input[y][x])
   }else{
      return {}
   }
}

solve_1::#force_no_inline proc(input:[]string)->(result:=0){
   input:=slice.clone(transmute([][]u8)input)
   for &line in input{
      line=slice.clone(line)
   }
   Y:=len(input)
   X:=len(input[0])
   for{
      done:=true
      for y in 0..<Y{
         for x in 0..<X{
            c:=input[y][x]
            if c=='.'{
               up:=input_directions(input,x,y-1)
               right:=input_directions(input,x+1,y)
               down:=input_directions(input,x,y+1)
               left:=input_directions(input,x-1,y)
               can_up:=.Down in up
               can_right:=.Left in right
               can_down:=.Up in down
               can_left:=.Right in left
               count:=int(can_up)+int(can_right)+int(can_down)+int(can_left)
               if count<=1{
                  fmt.println("?",x,y)
               }else if count==2{
                  if can_up{
                     if can_right{
                        input[y][x]='L'
                     }else if can_down{
                        input[y][x]='|'
                     }else if can_left{
                        input[y][x]='J'
                     }
                  }else if can_right{
                     if can_down{
                        input[y][x]='F'
                     }else if can_left{
                        input[y][x]='-'
                     }
                  }else if can_down{
                     if can_left{
                        input[y][x]='7'
                     }
                  }
                  assert(input[y][x]!='.')
                  done=false
               }else{
                  must_up:=can_up&&card(up)==2
                  must_right:=can_right&&card(right)==2
                  must_down:=can_down&&card(down)==2
                  must_left:=can_left&&card(left)==2
                  count:=int(must_up)+int(must_right)+int(must_down)+int(must_left)
                  if count==2{
                     if must_up{
                        if must_right{
                           input[y][x]='L'
                        }else if must_down{
                           input[y][x]='|'
                        }else if must_left{
                           input[y][x]='J'
                        }
                     }else if must_right{
                        if must_down{
                           input[y][x]='F'
                        }else if must_left{
                           input[y][x]='-'
                        }
                     }else if must_down{
                        if must_left{
                           input[y][x]='7'
                        }
                     }
                     assert(input[y][x]!='.')
                     done=false
                  }
               }
            }
         }
      }
      if done{
         break
      }
   }
   print_times:map[u8]int
   print_times['|']=2
   print_times['-']=3
   print_times['F']=5
   print_times['7']=7
   print_times['L']=11
   print_times['J']=13
   for y in 0..<Y{
      for x in 0..<X{
         result+=print_times[input[y][x]]*(1+y+1000*x)
      }
   }
   return result
}

solve_2::#force_no_inline proc(raw_input:[]string)->(result:=0){
   Y:=len(raw_input)
   X:=len(raw_input[0])
   W::142
   assert(Y<=W-2&&X<=W-2)
   input:[W*W]Directions
   traces:=0
   for y in 0..<Y{
      for x in 0..<X{
         input[(y+1)*W+(x+1)]=directions(raw_input[y][x])
         if raw_input[y][x]!='#'{
            traces+=1
         }
      }
   }
   for{
      done:=true
      for y in 1..=Y{
         for x in 1..=X{
            this:=&input[y*W+x]
            if card(this^)>2{
               up:=input[(y-1)*W+x]
               right:=input[y*W+(x+1)]
               down:=input[(y+1)*W+x]
               left:=input[y*W+(x-1)]
               can:Directions
               if .Down in up do can|={.Up}
               if .Left in right do can|={.Right}
               if .Up in down do can|={.Down}
               if .Right in left do can|={.Left}
               can&=this^
               if this^!=can{
                  this^=can
                  done=false
               }
               must:Directions
               if .Up in can&&card(up)==2 do must|={.Up}
               if .Right in can&&card(right)==2 do must|={.Right}
               if .Down in can&&card(down)==2 do must|={.Down}
               if .Left in can&&card(left)==2 do must|={.Left}
               if card(must)==2{
                  if this^!=must{
                     this^=must
                     done=false
                  }
               }else if card(must)==1{
                  start:=[2]int{x,y}
                  cur:=start
                  next:=cur
                  for m in must{
                     switch m{
                        case .Up: next.y-=1
                        case .Right: next.x+=1
                        case .Down: next.y+=1
                        case .Left: next.x-=1
                     }
                     break
                  }
                  length:=2
                  for{
                     ds:=input[next.y*W+next.x]
                     if card(ds)!=2{
                        if next==([2]int{x,y-1}){
                           this^&~={.Up}
                        }else if next==([2]int{x+1,y}){
                           this^&~={.Right}
                        }else if next==([2]int{x,y+1}){
                           this^&~={.Down}
                        }else if next==([2]int{x-1,y}){
                           this^&~={.Left}
                        }
                        done=false
                        break
                     }
                     next2:=next
                     for d in ds{
                        try:=next2
                        switch d{
                           case .Up: try.y-=1
                           case .Right: try.x+=1
                           case .Down: try.y+=1
                           case .Left: try.x-=1
                        }
                        if try!=cur{
                           next2=try
                           break
                        }
                     }
                     if next2==start{
                        if length<traces{
                           if next==(start+[2]int{0,-1}){
                              this^&~={.Up}
                           }else if next==(start+[2]int{1,0}){
                              this^&~={.Right}
                           }else if next==(start+[2]int{0,1}){
                              this^&~={.Down}
                           }else if next==(start+[2]int{-1,0}){
                              this^&~={.Left}
                           }
                           done=false
                        }
                        break
                     }
                     cur=next
                     next=next2
                     length+=1
                  }
               }
            }
         }
      }
      if done{
         break
      }
   }
   print_times:map[u8]int
   print_times['|']=2
   print_times['-']=3
   print_times['F']=5
   print_times['7']=7
   print_times['L']=11
   print_times['J']=13
   for y in 1..=Y{
      for x in 1..=X{
         d:=input[y*W+x]
         for c in chars{
            if directions(c)==d{
               result+=print_times[c]*(1+(y-1)+1000*(x-1))
               //fmt.print(rune(c))
               break
            }
         }
      }
      //fmt.println()
   }
   //fmt.println()
   return result
}

main::proc(){
   when ODIN_DEBUG{
      original_allocator:=context.allocator
      tracking_allocator:mem.Tracking_Allocator
      mem.tracking_allocator_init(&tracking_allocator,original_allocator)
      tracking_allocator.bad_free_callback=mem.tracking_allocator_bad_free_callback_add_to_array
      context.allocator=mem.tracking_allocator(&tracking_allocator)
      defer{
         good:=true
         bad_alloc_count:=len(tracking_allocator.allocation_map)
         if bad_alloc_count>0{
            good=false
            fmt.eprintfln("=== %v allocations not freed: ===",bad_alloc_count)
            for _,entry in tracking_allocator.allocation_map{
               fmt.eprintfln("- %v bytes @ %v",entry.size,entry.location)
            }
         }
         bad_free_count:=len(tracking_allocator.bad_free_array)
         if bad_free_count>0{
            good=false
            fmt.eprintfln("=== %v incorrect frees: ===",bad_free_count)
            for entry in tracking_allocator.bad_free_array{
               fmt.eprintfln("- %p @ %v",entry.memory,entry.location)
            }
         }
         if good{
            fmt.println("=== all allocations freed ===")
         }
         context.allocator=original_allocator
         mem.tracking_allocator_destroy(&tracking_allocator)
      }
   }

   DO_EXAMPLE_1::true
   DO_INPUT_1  ::true
   DO_EXAMPLE_2::true
   DO_INPUT_2  ::true
   DO_WARMING  ::0
   DO_TIMING   ::1

   example_1:=[]string{
      "..........",
      ".|.F..|...",
      "..|....-..",
      "...L.F-..J",
      "L...#...-.",
      ".....-...|",
      "..7#L..|..",
      "|.........",
      "..||..-.-.",
      ".........."
   }

   example_2:=example_1

   input_raw,err:=os.read_entire_file("input",context.allocator)
   if err!=nil{
      fmt.println("ERROR: failed opening file 'input':",os.error_string(err))
      os.exit(1)
   }
   defer delete(input_raw,context.allocator)
   input_split:=strings.split_lines(string(input_raw),context.allocator)
   defer delete(input_split,context.allocator)
   input:=input_split[:len(input_split)-1] if len(slice.last(input_split))==0 else input_split

   when DO_EXAMPLE_1{
      answer_example_1:intrinsics.type_proc_return_type(type_of(solve_1),0)
      durations_example_1:[DO_TIMING]time.Duration
      when DO_WARMING>0{
         for _ in 0..<DO_WARMING{
            answer_example_1=solve_1(example_1)
         }
      }
      for i in 0..<DO_TIMING{
         start_example_1:=time.tick_now()
         answer_example_1=solve_1(example_1)
         durations_example_1[i]=time.tick_since(start_example_1)
      }
   }

   when DO_INPUT_1{
      answer_input_1:intrinsics.type_proc_return_type(type_of(solve_1),0)
      durations_input_1:[DO_TIMING]time.Duration
      when DO_WARMING>0{
         for _ in 0..<DO_WARMING{
            answer_input_1=solve_1(input)
         }
      }
      for i in 0..<DO_TIMING{
         start_input_1:=time.tick_now()
         answer_input_1=solve_1(input)
         durations_input_1[i]=time.tick_since(start_input_1)
      }
   }

   when DO_EXAMPLE_2{
      answer_example_2:intrinsics.type_proc_return_type(type_of(solve_2),0)
      durations_example_2:[DO_TIMING]time.Duration
      when DO_WARMING>0{
         for _ in 0..<DO_WARMING{
            answer_example_2=solve_2(example_2)
         }
      }
      for i in 0..<DO_TIMING{
         start_example_2:=time.tick_now()
         answer_example_2=solve_2(example_2)
         durations_example_2[i]=time.tick_since(start_example_2)
      }
   }

   when DO_INPUT_2{
      answer_input_2:intrinsics.type_proc_return_type(type_of(solve_2),0)
      durations_input_2:[DO_TIMING]time.Duration
      when DO_WARMING>0{
         for _ in 0..<DO_WARMING{
            answer_input_2=solve_2(input)
         }
      }
      for i in 0..<DO_TIMING{
         start_input_2:=time.tick_now()
         answer_input_2=solve_2(input)
         durations_input_2[i]=time.tick_since(start_input_2)
      }
   }

   when DO_EXAMPLE_1 do slice.sort(durations_example_1[:])
   when DO_INPUT_1   do slice.sort(durations_input_1  [:])
   when DO_EXAMPLE_2 do slice.sort(durations_example_2[:])
   when DO_INPUT_2   do slice.sort(durations_input_2  [:])

   when DO_TIMING==1{
      when DO_EXAMPLE_1 do fmt.printfln("Example 1 took % 11.3fµs: %v",time.duration_microseconds(durations_example_1[0]),answer_example_1)
      when DO_INPUT_1   do fmt.printfln("Input   1 took % 11.3fµs: %v",time.duration_microseconds(durations_input_1  [0]),answer_input_1  )
      when DO_EXAMPLE_2 do fmt.printfln("Example 2 took % 11.3fµs: %v",time.duration_microseconds(durations_example_2[0]),answer_example_2)
      when DO_INPUT_2   do fmt.printfln("Input   2 took % 11.3fµs: %v",time.duration_microseconds(durations_input_2  [0]),answer_input_2  )
   }else{
      CUTOFF_START::DO_TIMING/10
      CUTOFF_END  ::DO_TIMING*9/10+1
      CUTOFF_COUNT::CUTOFF_END-CUTOFF_START

      when DO_EXAMPLE_1 do average_example_1:=time.duration_microseconds(math.sum(durations_example_1[CUTOFF_START:CUTOFF_END])/CUTOFF_COUNT)
      when DO_INPUT_1   do average_input_1  :=time.duration_microseconds(math.sum(durations_input_1  [CUTOFF_START:CUTOFF_END])/CUTOFF_COUNT)
      when DO_EXAMPLE_2 do average_example_2:=time.duration_microseconds(math.sum(durations_example_2[CUTOFF_START:CUTOFF_END])/CUTOFF_COUNT)
      when DO_INPUT_2   do average_input_2  :=time.duration_microseconds(math.sum(durations_input_2  [CUTOFF_START:CUTOFF_END])/CUTOFF_COUNT)

      when DO_EXAMPLE_1 do min_example_1:=time.duration_microseconds(durations_example_1[CUTOFF_START])
      when DO_INPUT_1   do min_input_1  :=time.duration_microseconds(durations_input_1  [CUTOFF_START])
      when DO_EXAMPLE_2 do min_example_2:=time.duration_microseconds(durations_example_2[CUTOFF_START])
      when DO_INPUT_2   do min_input_2  :=time.duration_microseconds(durations_input_2  [CUTOFF_START])

      when DO_EXAMPLE_1 do max_example_1:=time.duration_microseconds(durations_example_1[CUTOFF_END-1])
      when DO_INPUT_1   do max_input_1  :=time.duration_microseconds(durations_input_1  [CUTOFF_END-1])
      when DO_EXAMPLE_2 do max_example_2:=time.duration_microseconds(durations_example_2[CUTOFF_END-1])
      when DO_INPUT_2   do max_input_2  :=time.duration_microseconds(durations_input_2  [CUTOFF_END-1])

      when DO_EXAMPLE_1 do fmt.printfln("Example 1 took % 11.3fµs - % 11.3fµs - % 11.3fµs: %v",min_example_1,average_example_1,max_example_1,answer_example_1)
      when DO_INPUT_1   do fmt.printfln("Input   1 took % 11.3fµs - % 11.3fµs - % 11.3fµs: %v",min_input_1  ,average_input_1  ,max_input_1  ,answer_input_1  )
      when DO_EXAMPLE_2 do fmt.printfln("Example 2 took % 11.3fµs - % 11.3fµs - % 11.3fµs: %v",min_example_2,average_example_2,max_example_2,answer_example_2)
      when DO_INPUT_2   do fmt.printfln("Input   2 took % 11.3fµs - % 11.3fµs - % 11.3fµs: %v",min_input_2  ,average_input_2  ,max_input_2  ,answer_input_2  )
   }
}
