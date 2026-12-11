package main

import "base:intrinsics"
import "core:fmt"
import "core:math"
import "core:mem"
import "core:os"
import "core:slice"
import "core:strings"
import "core:time"

solve_1::#force_no_inline proc(input:[]string)->(result:=0){
   FILE::"part_1.odin"
   when #exists(FILE){
      if len(input)==12{
         return part_1_example()
      }else{
         return part_1_input()
      }
   }else{
      content:strings.Builder
      strings.builder_init(&content)
      exists:=os.exists(FILE)
      if !exists{
         fmt.sbprintfln(&content,"package main")
      }
      name:string
      done:^bool
      if len(input)==12{
         name="part_1_example"
         @static done_example:=false
         done=&done_example
      }else{
         name="part_1_input"
         @static done_input:=false
         done=&done_input
      }
      if done^{
         return -2
      }
      done^=true
      fmt.sbprintfln(&content,"")
      fmt.sbprintfln(&content,"%s::proc()->int{{",name)
      fmt.sbprintfln(&content,"   acc:=2026")
      for line in input{
         if strings.contains(line,"if"){
            fmt.sbprintfln(&content,"   %s else acc",line)
         }else{
            fmt.sbprintfln(&content,"   %s",line)
         }
      }
      fmt.sbprintfln(&content,"   return acc")
      fmt.sbprintfln(&content,"}}")
      generated,err:=os.open(FILE,{.Write,.Create,.Append})
      ensure(err==nil)
      os.write(generated,content.buf[:])
      os.close(generated)
      if !exists{
         fmt.println("created "+FILE)
      }else{
         fmt.println("appended to "+FILE)
      }
      return -1
   }
}

simplify::proc(ranges:^[dynamic][2]int){
   slice.sort_by(ranges[:],proc(l,r:[2]int)->bool{return l[0]<r[0]})
   for i:=0;i<len(ranges)-1;i+=1{
      cur:=&ranges[i]
      nexti:=i+1
      for nexti<len(ranges){
         next:=ranges[nexti]
         if next[0]<=cur[1]{
            if cur[1]<next[1]{
               cur[1]=next[1]
            }
            nexti+=1
            continue
         }
         break
      }
      if nexti>i+1{
         remove_range(ranges,i+1,nexti)
      }
   }
   return
}

solve_2::#force_no_inline proc(input:[]string)->(result:=0){
   FILE::"part_2.odin"
   when #exists(FILE){
      if len(input)==12{
         return part_2_example()
      }else{
         return part_2_input()
      }
   }else{
      content:strings.Builder
      strings.builder_init(&content)
      exists:=os.exists(FILE)
      if !exists{
         fmt.sbprintfln(&content,"package main")
      }
      name:string
      done:^bool
      if len(input)==12{
         name="part_2_example"
         @static done_example:=false
         done=&done_example
      }else{
         name="part_2_input"
         @static done_input:=false
         done=&done_input
      }
      if done^{
         return -2
      }
      done^=true
      fmt.sbprintfln(&content,"")
      fmt.sbprintfln(&content,"%s::proc()->int{{",name)
      fmt.sbprintfln(&content,"   ranges:[dynamic][2]int")
      fmt.sbprintfln(&content,"   append(&ranges,{{2026,2027}})")
      #reverse for line in input{
         parts:=strings.fields(line)
         if strings.contains(line,"if"){
            fmt.sbprintfln(&content,"   {{")
            fmt.sbprintfln(&content,"      next_ranges:[dynamic][2]int")
            fmt.sbprintfln(&content,"      for range in ranges{{")
            fmt.sbprintfln(&content,"         yes:[2]int")
            if parts[2]=="acc"{
               if parts[3]=="+"{
                  fmt.sbprintfln(&content,"         yes=range- %v",parts[4])
               }else{
                  fmt.sbprintfln(&content,"         yes=range+%v",parts[4])
               }
            }else{
               assert(parts[4]=="acc")
               if parts[3]=="+"{
                  fmt.sbprintfln(&content,"         yes=range- %v",parts[2])
               }else{
                  fmt.sbprintfln(&content,"         yes[0]=%v-(range[1]-1)",parts[2])
                  fmt.sbprintfln(&content,"         yes[1]=(%v-range[0])+1",parts[2])
               }
            }
            if parts[7]==">"{
               //0,20 >10 -> 11,20
               fmt.sbprintfln(&content,"         if %s+1<=yes[1]{{",parts[8])
               fmt.sbprintfln(&content,"            append(&next_ranges,{{max(yes[0],%s+1),yes[1]}})",parts[8])
               fmt.sbprintfln(&content,"         }}")
               //0,20 !>10 -> 0,11
               fmt.sbprintfln(&content,"         if range[0]<%s+1{{",parts[8])
               fmt.sbprintfln(&content,"            append(&next_ranges,{{range[0],min(range[1],%s+1)}})",parts[8])
               fmt.sbprintfln(&content,"         }}")
            }else{
               //0,20 <10 -> 0,10
               fmt.sbprintfln(&content,"         if yes[0]<%s{{",parts[8])
               fmt.sbprintfln(&content,"            append(&next_ranges,{{yes[0],min(yes[1],%s)}})",parts[8])
               fmt.sbprintfln(&content,"         }}")
               //0,20 !<10 -> 10,20
               fmt.sbprintfln(&content,"         if %s<=range[1]{{",parts[8])
               fmt.sbprintfln(&content,"            append(&next_ranges,{{max(range[0],%s),range[1]}})",parts[8])
               fmt.sbprintfln(&content,"         }}")
            }
            fmt.sbprintfln(&content,"      }}")
            fmt.sbprintfln(&content,"      simplify(&next_ranges)")
            fmt.sbprintfln(&content,"      delete(ranges)")
            fmt.sbprintfln(&content,"      ranges=next_ranges")
            fmt.sbprintfln(&content,"   }}")
         }else{
            if parts[2]=="acc"{
               fmt.sbprintfln(&content,"   for &range in ranges{{")
               if parts[3]=="+"{
                  fmt.sbprintfln(&content,"      range-=%v",parts[4])
               }else{
                  fmt.sbprintfln(&content,"      range+=%v",parts[4])
               }
               fmt.sbprintfln(&content,"   }}")
            }else{
               assert(parts[4]=="acc")
               fmt.sbprintfln(&content,"   for &range in ranges{{")
               if parts[3]=="+"{
                  fmt.sbprintfln(&content,"      range-=%v",parts[2])
               }else{
                  fmt.sbprintfln(&content,"      range_0:=range[0]")
                  fmt.sbprintfln(&content,"      range[0]=%v-(range[1]-1)",parts[2])
                  fmt.sbprintfln(&content,"      range[1]=(%v-range_0)+1",parts[2])
               }
               fmt.sbprintfln(&content,"   }}")
            }
         }
      }
      fmt.sbprintfln(&content,"   result:=0")
      fmt.sbprintfln(&content,"   for range in ranges{{")
      fmt.sbprintfln(&content,"      result+=range[1]-range[0]")
      fmt.sbprintfln(&content,"   }}")
      fmt.sbprintfln(&content,"   delete(ranges)")
      fmt.sbprintfln(&content,"   return result")
      fmt.sbprintfln(&content,"}}")
      generated,err:=os.open(FILE,{.Write,.Create,.Append})
      ensure(err==nil)
      os.write(generated,content.buf[:])
      os.close(generated)
      if !exists{
         fmt.println("created "+FILE)
      }else{
         fmt.println("appended to "+FILE)
      }
      return -1
   }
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
      "acc = acc + 48 if acc < 460",
      "acc = 1538 - acc",
      "acc = 2109 - acc if acc > 1055",
      "acc = acc + 513",
      "acc = acc + -8 if acc > 1554",
      "acc = 3937 - acc",
      "acc = 4773 - acc if acc > 2385",
      "acc = acc + 1 if acc > 2380",
      "acc = 4765 - acc if acc < 2382",
      "acc = acc + -1 if acc < 2384",
      "acc = 4769 - acc if acc < 2385",
      "acc = acc + -359"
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
