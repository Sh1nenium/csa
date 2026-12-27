pub mod avx2;
#[cfg(target_feature = "avx512f")]
pub mod avx512;
pub mod huge;
pub mod naive;
pub mod pool;
pub mod util;
