//! страницы 2 МБ
use std::alloc::{AllocError, Allocator, Layout};
use std::ptr::{NonNull, null_mut};

const P2M: usize = 2 << 20;

#[derive(Clone, Copy, Default, Debug)]
pub struct Huge;

unsafe impl Allocator for Huge {
    fn allocate(&self, l: Layout) -> Result<NonNull<[u8]>, AllocError> {
        if l.size() == 0 {
            let p = NonNull::new(l.align() as *mut u8).ok_or(AllocError)?;
            return Ok(NonNull::slice_from_raw_parts(p, 0));
        }
        if l.align() > P2M {
            return Err(AllocError);
        }
        let len = l.size().next_multiple_of(P2M);
        unsafe {
            let raw = libc::mmap(
                null_mut(),
                len + P2M,
                libc::PROT_READ | libc::PROT_WRITE,
                libc::MAP_PRIVATE | libc::MAP_ANONYMOUS,
                -1,
                0,
            );
            if raw == libc::MAP_FAILED {
                return Err(AllocError);
            }
            let head = (raw as usize).next_multiple_of(P2M) - raw as usize;
            let p = raw.byte_add(head);
            if head > 0 {
                libc::munmap(raw, head);
            }
            libc::munmap(p.byte_add(len), P2M - head);
            libc::madvise(p, len, libc::MADV_HUGEPAGE);
            Ok(NonNull::slice_from_raw_parts(
                NonNull::new_unchecked(p as *mut u8),
                len,
            ))
        }
    }

    fn allocate_zeroed(&self, l: Layout) -> Result<NonNull<[u8]>, AllocError> {
        self.allocate(l)
    }

    unsafe fn deallocate(&self, p: NonNull<u8>, l: Layout) {
        if l.size() > 0 {
            unsafe { libc::munmap(p.as_ptr().cast(), l.size().next_multiple_of(P2M)) };
        }
    }
}

pub type HVec = Vec<f32, Huge>;

pub fn zeros(n: usize) -> HVec {
    let mut v = Vec::with_capacity_in(n, Huge);
    unsafe { v.set_len(n) };
    v
}
