package main

import "base:intrinsics"
import "core:fmt"
import "core:math"
import "core:mem"
import "core:os"
import "core:slice"
import "core:strings"
import "core:time"

//https://github.com/SOBEX/odin-z3-bindings
import z3 "./odin-z3-bindings"

ctx:z3.Context
optimize:z3.Optimize
string_sort:z3.Sort
int_sort:z3.Sort
str_r:z3.Ast
str_o:z3.Ast
str_y:z3.Ast
str_g:z3.Ast
str_b:z3.Ast
str_v:z3.Ast

z3_init::proc(string_solver:=cstring(""),threads:=1)->(ctx:z3.Context,optimize:z3.Optimize){
   cfg:=z3.mk_config()
   ctx=z3.mk_context(cfg)
   z3.del_config(cfg)
   optimize=z3.mk_optimize(ctx)
   z3.optimize_inc_ref(ctx,optimize)

   params:=z3.mk_params(ctx)
   z3.params_inc_ref(ctx,params)
   defer z3.params_dec_ref(ctx,params)
   params_set:=false

   if string_solver!=""{
      z3.params_set_symbol(ctx,params,z3.mk_string_symbol(ctx,"string_solver"),z3.mk_string_symbol(ctx,string_solver))
      params_set=true
   }

   if threads>=2{
      z3.params_set_uint(ctx,params,z3.mk_string_symbol(ctx,"threads"),u32(threads))
      params_set=true
   }

   if params_set{
      z3.optimize_set_params(ctx,optimize,params)
   }

   return ctx,optimize
}

z3_destroy::proc(ctx:z3.Context,optimize:z3.Optimize){
   z3.optimize_dec_ref(ctx,optimize)
   z3.del_context(ctx)
}

solve::proc(barcode:string)->int{
   barcode:=transmute([]u8)barcode
   z3.optimize_push(ctx,optimize)
   defer z3.optimize_pop(ctx,optimize)
   pattern:=z3.mk_const(ctx,z3.mk_string_symbol(ctx,"pattern"),string_sort)
   length:=z3.mk_seq_length(ctx,pattern)
   z3.optimize_assert(ctx,optimize,z3.mk_gt(ctx,length,z3.mk_int(ctx,0,int_sort)))
   for c,i in barcode{
      switch c{
         case 'r': z3.optimize_assert(ctx,optimize,z3.mk_eq(ctx,z3.mk_seq_at(ctx,pattern,z3.mk_mod(ctx,z3.mk_int(ctx,i32(i),int_sort),length)),str_r))
         case 'o': z3.optimize_assert(ctx,optimize,z3.mk_eq(ctx,z3.mk_seq_at(ctx,pattern,z3.mk_mod(ctx,z3.mk_int(ctx,i32(i),int_sort),length)),str_o))
         case 'y': z3.optimize_assert(ctx,optimize,z3.mk_eq(ctx,z3.mk_seq_at(ctx,pattern,z3.mk_mod(ctx,z3.mk_int(ctx,i32(i),int_sort),length)),str_y))
         case 'g': z3.optimize_assert(ctx,optimize,z3.mk_eq(ctx,z3.mk_seq_at(ctx,pattern,z3.mk_mod(ctx,z3.mk_int(ctx,i32(i),int_sort),length)),str_g))
         case 'b': z3.optimize_assert(ctx,optimize,z3.mk_eq(ctx,z3.mk_seq_at(ctx,pattern,z3.mk_mod(ctx,z3.mk_int(ctx,i32(i),int_sort),length)),str_b))
         case 'v': z3.optimize_assert(ctx,optimize,z3.mk_eq(ctx,z3.mk_seq_at(ctx,pattern,z3.mk_mod(ctx,z3.mk_int(ctx,i32(i),int_sort),length)),str_v))
      }
   }
   goal:=z3.optimize_minimize(ctx,optimize,length)
   ensure(z3.optimize_check(ctx,optimize,0,nil)==.TRUE)
   model:=z3.optimize_get_model(ctx,optimize)
   z3.model_inc_ref(ctx,model)
   defer z3.model_dec_ref(ctx,model)
   result_ast:z3.Ast
   ensure(z3.model_eval(ctx,model,length,true,&result_ast))
   result:i32
   ensure(z3.get_numeral_int(ctx,result_ast,&result))
   when true{
      pattern_ast:z3.Ast
      ensure(z3.model_eval(ctx,model,pattern,true,&pattern_ast))
      pattern_str:=z3.get_string(ctx,pattern_ast)
      ensure(pattern_str!=nil)
      fmt.println(string(barcode),"->",result,pattern_str)
   }
   return int(result)
}

solve_1::#force_no_inline proc(input:[]string)->(result:=0){
   for line in input{
      result+=solve(line)
   }
   return result
}

solve_2::#force_no_inline proc(input:[]string)->(result:=0){
   full:=strings.concatenate(input)
   return solve(full)
}

main::proc(){
   ctx,optimize=z3_init()
   defer z3_destroy(ctx,optimize)
   string_sort=z3.mk_string_sort(ctx)
   int_sort=z3.mk_int_sort(ctx)
   str_r=z3.mk_string(ctx,"r")
   str_o=z3.mk_string(ctx,"o")
   str_y=z3.mk_string(ctx,"y")
   str_g=z3.mk_string(ctx,"g")
   str_b=z3.mk_string(ctx,"b")
   str_v=z3.mk_string(ctx,"v")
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
   DO_INPUT_2  ::false
   DO_WARMING  ::0
   DO_TIMING   ::1

   example_1:=[]string{
      "rgbrgbrgbr",
      "?rv",
      "o??v???y",
      "??bg?v??",
      "??b?????",
      "???"
   }

   example_2:=[]string{
      "rro??",
      "?g",
      "?g???",
      "??r?????",
      "??g?",
      "??",
      "yy?v?o",
      "???v",
      "b?g??",
      "?y??v?or",
      "????r?o",
      "??",
      "?????",
      "?r??v?r"
   }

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
