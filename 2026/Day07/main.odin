package main

import "base:intrinsics"
import "core:fmt"
import "core:math"
import "core:mem"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:time"

Pos::[2]int
Offset::struct{offset:Pos,other:string}
Between::[2]string

solve_1::#force_no_inline proc(input:[]string)->(result:[2]int){
   coords:map[string]Pos
   offsets:map[string]Offset
   betweens:map[string]Between
   for line in input{
      if strings.contains(line,"is at"){
         _y:=line
         node:=strings.split_iterator(&_y," is at ") or_else panic("")
         _x:=strings.split_iterator(&_y,",") or_else panic("")
         x:=strconv.parse_int(_x) or_else panic("")
         y:=strconv.parse_int(_y) or_else panic("")
         coords[node]={x,y}
      }else if strings.contains(line,"between"){
         right:=line
         node:=strings.split_iterator(&right," is between ") or_else panic("")
         left:=strings.split_iterator(&right," and ") or_else panic("")
         betweens[node]={left,right}
      }else{
         other:=line
         node:=strings.split_iterator(&other," is ") or_else panic("")
         _x:=strings.split_iterator(&other,",") or_else panic("")
         _y:=strings.split_iterator(&other," from ") or_else panic("")
         x:=strconv.parse_int(_x) or_else panic("")
         y:=strconv.parse_int(_y) or_else panic("")
         offsets[node]={{x,y},other}
      }
   }
   for{
      done:=true
      for node,offset in offsets{
         if offset.other in coords{
            coord:=coords[offset.other]
            coords[node]=coord+offset.offset
            delete_key(&offsets,node)
            done=false
         }
      }
      for node,between in betweens{
         if between[0] in coords&&between[1] in coords{
            left:=coords[between[0]]
            right:=coords[between[1]]
            coords[node]=(left+right)/2
            delete_key(&betweens,node)
            done=false
         }
      }
      if done{
         break
      }
   }
   return coords["SHOVEL"]
}

import z3 "./odin-z3-bindings"

unslice::#force_inline proc(slice:[]$T)->(n:int,data:[^]T){
   return len(slice),raw_data(slice)
}

solve_2::#force_no_inline proc(input:[]string)->(result:[2]f64){
   cfg:=z3.mk_config()
   defer z3.del_config(cfg)
   ctx:=z3.mk_context(cfg)
   defer z3.del_context(ctx)
   solver:=z3.mk_solver(ctx)
   z3.solver_inc_ref(ctx,solver)
   defer z3.solver_dec_ref(ctx,solver)
   real_sort:=z3.mk_real_sort(ctx)
   for line in input{
      if strings.contains(line,"is at"){
         _y:=line
         node:=strings.split_iterator(&_y," is at ") or_else panic("")
         _x:=strings.split_iterator(&_y,",") or_else panic("")
         x:=strconv.parse_int(_x) or_else panic("")
         y:=strconv.parse_int(_y) or_else panic("")
         z3.solver_assert(ctx,solver,z3.mk_eq(ctx,z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(node,"_x",sep="")),real_sort),z3.mk_real(ctx,i32(x),1)))
         z3.solver_assert(ctx,solver,z3.mk_eq(ctx,z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(node,"_y",sep="")),real_sort),z3.mk_real(ctx,i32(y),1)))
      }else if strings.contains(line,"between"){
         right:=line
         node:=strings.split_iterator(&right," is between ") or_else panic("")
         left:=strings.split_iterator(&right," and ") or_else panic("")
         x:=[]z3.Ast{z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(left,"_x",sep="")),real_sort),z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(right,"_x",sep="")),real_sort)}
         y:=[]z3.Ast{z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(left,"_y",sep="")),real_sort),z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(right,"_y",sep="")),real_sort)}
         z3.solver_assert(ctx,solver,z3.mk_eq(ctx,z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(node,"_x",sep="")),real_sort),z3.mk_div(ctx,z3.mk_add(ctx,unslice(x)),z3.mk_real(ctx,2,1))))
         z3.solver_assert(ctx,solver,z3.mk_eq(ctx,z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(node,"_y",sep="")),real_sort),z3.mk_div(ctx,z3.mk_add(ctx,unslice(y)),z3.mk_real(ctx,2,1))))
      }else{
         other:=line
         node:=strings.split_iterator(&other," is ") or_else panic("")
         _x:=strings.split_iterator(&other,",") or_else panic("")
         _y:=strings.split_iterator(&other," from ") or_else panic("")
         x:=strconv.parse_int(_x) or_else panic("")
         y:=strconv.parse_int(_y) or_else panic("")
         xs:=[]z3.Ast{z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(other,"_x",sep="")),real_sort),z3.mk_real(ctx,i32(x),1)}
         ys:=[]z3.Ast{z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(other,"_y",sep="")),real_sort),z3.mk_real(ctx,i32(y),1)}
         z3.solver_assert(ctx,solver,z3.mk_eq(ctx,z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(node,"_x",sep="")),real_sort),z3.mk_add(ctx,unslice(xs))))
         z3.solver_assert(ctx,solver,z3.mk_eq(ctx,z3.mk_const(ctx,z3.mk_string_symbol(ctx,fmt.ctprint(node,"_y",sep="")),real_sort),z3.mk_add(ctx,unslice(ys))))
      }
   }
   ensure(z3.solver_check(ctx,solver)==.TRUE)
   model:=z3.solver_get_model(ctx,solver)
   z3.model_inc_ref(ctx,model)
   defer z3.model_dec_ref(ctx,model)
   x_ast:z3.Ast
   ensure(z3.model_eval(ctx,model,z3.mk_const(ctx,z3.mk_string_symbol(ctx,"X_x"),real_sort),false,&x_ast))
   x:=z3.get_numeral_double(ctx,x_ast)
   y_ast:z3.Ast
   ensure(z3.model_eval(ctx,model,z3.mk_const(ctx,z3.mk_string_symbol(ctx,"X_y"),real_sort),false,&y_ast))
   y:=z3.get_numeral_double(ctx,y_ast)
   return {x,y}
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
   DO_EXAMPLE_2::false
   DO_INPUT_2  ::true
   DO_WARMING  ::0
   DO_TIMING   ::1

   example_1:=[]string{
      "A is at 10606,13707",
      "B is +17,-161 from A",
      "C is -91,+60 from D",
      "E is at 10379,13888",
      "G is +0,-0 from H",
      "SHOVEL is between F and C",
      "F is at 9960,13817",
      "D is between E and B"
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
