package main

import "core:bufio"
import "core:fmt"
import "core:mem"
import "core:os"
import "core:slice"

precompute::proc(X,Y:$T){
   squares:[dynamic][4][2]T
   defer delete(squares)
   for y1 in 0..<Y{
      for x1 in 0..<X{
         for y2 in 0..<Y{
            for x2 in 0..<X{
               p1:=[2]T{x1,y1}
               p2:=[2]T{x2,y2}
               d:=[2]T{p1.y-p2.y,p2.x-p1.x}
               p3:=p1+d
               p4:=p2+d
               if !(0<=p3.y&&p3.y<Y) do continue
               if !(0<=p3.x&&p3.x<X) do continue
               if !(0<=p4.y&&p4.y<Y) do continue
               if !(0<=p4.x&&p4.x<X) do continue
               if p1==p2 do continue
               if p1==p3 do continue
               if p1==p4 do continue
               if p2==p3 do continue
               if p2==p4 do continue
               if p3==p4 do continue
               square:=[4][2]T{p1,p2,p3,p4}
               slice.sort_by(square[:],proc(l,r:[2]T)->bool{
                  if l.y!=r.y{
                     return l.y<r.y
                  }
                  return l.x<r.x
               })
               append(&squares,square)
            }
         }
      }
   }
   slice.sort_by(squares[:],proc(l,r:[4][2]T)->bool{
      for i in 0..<4{
         if l[i].y!=r[i].y{
            return l[i].y<r[i].y
         }
         if l[i].x!=r[i].x{
            return l[i].x<r[i].x
         }
      }
      return false
   })
   unique_squares:=slice.unique(squares[:])
   f,err:=os.create(fmt.tprintf("precomputed_%dx%d.data",X,Y))
   assert(err==nil)
   defer os.close(f)
   writer:bufio.Writer
   bufio.writer_init(&writer,os.to_writer(f))
   defer bufio.writer_destroy(&writer)
   defer bufio.writer_flush(&writer)
   for &square in slice.unique(unique_squares){
      bufio.writer_write(&writer,mem.ptr_to_bytes(&square))
   }
}

check_precomputed::#force_inline proc(input:[]string,squares:[][4][2]$T)->(result:=0)#no_bounds_check{
   for square in squares{
      if input[square.x.y][square.x.x]=='#'&&
         input[square.y.y][square.y.x]=='#'&&
         input[square.z.y][square.z.x]=='#'&&
         input[square.w.y][square.w.x]=='#'{
            result+=1
         }
   }
   return result
}

@rodata squares_5x5:=#load("precomputed_5x5.data",[][4][2]int)

@rodata squares_7x7:=#load("precomputed_7x7.data",[][4][2]int)

when #exists("precomputed_141x141.data"){
   @rodata squares_141x141:=#load("precomputed_141x141.data",[][4][2]u8)
}
