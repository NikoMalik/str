.pushsection .data.rel.ro.str_pick, "aw", @progbits
.balign 8
pick_rules_copy_no:
    RULE STR_ZMM|STR_ERMS|STR_AMD|STR_FSRM|STR_FAST_REP|LARGE_L3_SHARE, F_L3_SHARE, 1, F_NONE, 0, .Lpick_copy_no_0
    RULE STR_ZMM|STR_ERMS|STR_AMD|STR_FSRM|STR_FAST_REP|LARGE_L3_SHARE, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE STR_ZMM|STR_ERMS|STR_AMD|STR_FAST_REP, F_L2, -6, F_NONE, 0, .Lpick_copy_no_2
    RULE STR_ZMM|STR_ERMS|STR_AMD|STR_FAST_REP, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE STR_ERMS|STR_AMD|STR_FSRM, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_no_3
    RULE STR_ERMS|STR_AMD|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_4
    RULE STR_AMD, F_NONE, 22, F_NONE, 0, .Lpick_copy_no_3
    RULE STR_AMD, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_4
    RULE STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL, F_L3_SHARE, 1, F_NONE, 0, .Lpick_copy_no_5
    RULE STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL, F_L2, -7, F_NONE, 0, .Lpick_copy_no_6
    RULE STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE STR_ZMM|STR_ERMS|STR_FSRM|LARGE_L3_SHARE, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_no_5
    RULE STR_ZMM|STR_ERMS|STR_FSRM|LARGE_L3_SHARE, F_L2, -9, F_NONE, 0, .Lpick_copy_no_6
    RULE STR_ZMM|STR_ERMS|STR_FSRM|LARGE_L3_SHARE, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE STR_ZMM|STR_ERMS|LARGE_L3_SHARE, F_L3_SHARE, 0, F_NONE, 0, .Lpick_copy_no_5
    RULE STR_ZMM|STR_ERMS|LARGE_L3_SHARE, F_L2, -8, F_NONE, 0, .Lpick_copy_no_6
    RULE STR_ZMM|STR_ERMS|LARGE_L3_SHARE, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE N150_PROFILE, F_L3_SHARE, 0, F_NONE, 0, .Lpick_copy_no_7
    RULE STR_AVX512|STR_ERMS|STR_FSRM, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_no_5
    RULE STR_AVX512|STR_ERMS|STR_FSRM, F_L2, -7, F_NONE, 0, .Lpick_copy_no_6
    RULE STR_AVX512|STR_ZMM|STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE STR_AVX512|STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_8
    RULE STR_ERMS|STR_FSRM|N150_PROFILE, F_L2, -7, F_NONE, 0, .Lpick_copy_no_6
    RULE STR_ZMM|STR_ERMS|STR_FSRM|N150_PROFILE, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE STR_ERMS|STR_FSRM|N150_PROFILE, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_8
    RULE STR_ERMS|STR_FSRM, F_L3_SHARE, 1, F_NONE, 0, .Lpick_copy_no_9
    RULE STR_ERMS|STR_FSRM, F_NONE, 12, F_NONE, 0, .Lpick_copy_no_6
    RULE STR_ZMM|STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_8
    RULE STR_AVX512|STR_JCC, F_L3_SHARE, 0, F_NONE, 0, .Lpick_copy_no_5
    RULE STR_AVX512|STR_JCC, F_L2, -3, F_NONE, 0, .Lpick_copy_no_6
    RULE STR_AVX512|STR_ZMM|STR_JCC, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_1
    RULE STR_AVX512|STR_JCC, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_8
    RULE STR_AVX512|STR_ERMS, F_L3_SHARE, -1, F_NONE, 0, .Lpick_copy_no_10
    RULE STR_AVX512|STR_ERMS, F_L1, 2, F_NONE, 0, .Lpick_copy_no_6
    RULE STR_AVX512|STR_ERMS, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_11
    RULE STR_AVX512|STR_L3_INCL, F_L3_SHARE, 1, F_NONE, 0, .Lpick_copy_no_12
    RULE STR_AVX512|STR_L3_INCL, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_11
    RULE STR_AVX512, F_L3_SHARE, -1, F_NONE, 0, .Lpick_copy_no_10
    RULE STR_AVX512, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_11
    RULE STR_ERMS, F_NONE, 21, F_NONE, 0, .Lpick_copy_no_13
    RULE STR_ERMS, F_NONE, 12, F_NONE, 0, .Lpick_copy_no_6
    RULE STR_ERMS, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_14
    RULE STR_L3_INCL, F_L1, 3, F_NONE, 20, .Lpick_copy_no_13
    RULE 0, F_L1, 3, F_NONE, 20, .Lpick_copy_no_15
    RULE 0, F_L1, 3, F_NONE, 0, .Lpick_copy_no_14
    RULE 0, F_NONE, 0, F_NONE, 0, .Lpick_copy_no_14
.Lpick_copy_no_0:
    .quad copy_no_nt_evex, copy_no_nt_evex
    .quad copy_no_nt_evex, copy_no_nt_evex
    .quad copy_no_nt_evex, copy_no_nt_evex
    .quad copy_no_nt_evex, copy_no_nt_evex
    .quad copy_no_nt_evex, copy_no_nt_evex
.Lpick_copy_no_1:
    .quad copy_of_loop_evex512, copy_of_loop_evex512
    .quad copy_of_loop_evex512, copy_of_loop_evex512
    .quad copy_of_loop_evex512, copy_of_loop_evex512
    .quad copy_of_loop_evex512, copy_of_loop_evex512
    .quad copy_of_loop_evex512, copy_of_loop_evex512
.Lpick_copy_no_2:
    .quad copy_no_rep_avx2, copy_no_rep_avx2
    .quad copy_no_rep_avx2, copy_no_rep_avx2
    .quad copy_no_rep_avx2, copy_no_rep_avx2
    .quad copy_no_rep_sse2, copy_no_rep_sse2
    .quad copy_no_rep_sse2, copy_no_rep_sse2
.Lpick_copy_no_3:
    .quad copy_no_nt_evex, copy_no_nt_evex
    .quad copy_no_nt_evex512, copy_no_nt_evex512
    .quad copy_no_nt_avx2, copy_no_nt_avx2
    .quad copy_no_nt_sse2, copy_no_nt_sse2
    .quad copy_no_nt_sse2, copy_no_nt_sse2
.Lpick_copy_no_4:
    .quad copy_no_loop_evex, copy_no_loop_evex
    .quad copy_no_loop_evex, copy_no_loop_evex
    .quad copy_no_loop_avx2, copy_no_loop_avx2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
.Lpick_copy_no_5:
    .quad copy_no_nt2_evex512, jcc.copy_no_nt2_evex512
    .quad copy_no_nt2_evex512, jcc.copy_no_nt2_evex512
    .quad copy_no_nt2_avx2, jcc.copy_no_nt2_avx2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
.Lpick_copy_no_6:
    .quad copy_no_rep_avx2, jcc.copy_no_rep_avx2
    .quad copy_no_rep_avx2, jcc.copy_no_rep_avx2
    .quad copy_no_rep_avx2, jcc.copy_no_rep_avx2
    .quad copy_no_rep_sse2, copy_no_rep_sse2
    .quad copy_no_rep_sse2, copy_no_rep_sse2
.Lpick_copy_no_7:
    .quad copy_no_nt_avx2, copy_no_nt_avx2
    .quad copy_no_nt_avx2, copy_no_nt_avx2
    .quad copy_no_nt_avx2, copy_no_nt_avx2
    .quad copy_no_nt_avx2, copy_no_nt_avx2
    .quad copy_no_nt_avx2, copy_no_nt_avx2
.Lpick_copy_no_8:
    .quad copy_no_loop_evex512, copy_no_loop_evex512
    .quad copy_no_loop_evex, jcc.copy_no_loop_evex
    .quad copy_no_loop_avx2, jcc.copy_no_loop_avx2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
.Lpick_copy_no_9:
    .quad copy_no_ntb_evex512, jcc.copy_no_ntb_evex512
    .quad copy_no_ntb_evex512, jcc.copy_no_ntb_evex512
    .quad copy_no_ntb_avx2, jcc.copy_no_ntb_avx2
    .quad copy_no_ntb_sse2, copy_no_ntb_sse2
    .quad copy_no_ntb_sse2, copy_no_ntb_sse2
.Lpick_copy_no_10:
    .quad copy_no_nt2_evex512, jcc.copy_no_nt2_evex512
    .quad copy_no_nt2_evex512, jcc.copy_no_nt2_evex512
    .quad copy_no_nt2_evex512, jcc.copy_no_nt2_evex512
    .quad copy_no_nt2_evex512, jcc.copy_no_nt2_evex512
    .quad copy_no_nt2_evex512, jcc.copy_no_nt2_evex512
.Lpick_copy_no_11:
    .quad copy_no_loop_evex512, copy_no_loop_evex512
    .quad copy_no_loop_evex, jcc.copy_no_loop_evex
    .quad copy_no_loop_evex, jcc.copy_no_loop_evex
    .quad copy_no_loop_evex, jcc.copy_no_loop_evex
    .quad copy_no_loop_evex, jcc.copy_no_loop_evex
.Lpick_copy_no_12:
    .quad copy_no_ntb_evex512, jcc.copy_no_ntb_evex512
    .quad copy_no_ntb_evex512, jcc.copy_no_ntb_evex512
    .quad copy_no_ntb_evex512, jcc.copy_no_ntb_evex512
    .quad copy_no_ntb_evex512, jcc.copy_no_ntb_evex512
    .quad copy_no_ntb_evex512, jcc.copy_no_ntb_evex512
.Lpick_copy_no_13:
    .quad copy_no_nt2_avx2, jcc.copy_no_nt2_avx2
    .quad copy_no_nt2_avx2, jcc.copy_no_nt2_avx2
    .quad copy_no_nt2_avx2, jcc.copy_no_nt2_avx2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
.Lpick_copy_no_14:
    .quad copy_no_loop_avx2, jcc.copy_no_loop_avx2
    .quad copy_no_loop_avx2, jcc.copy_no_loop_avx2
    .quad copy_no_loop_avx2, jcc.copy_no_loop_avx2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
    .quad copy_no_loop_sse2, copy_no_loop_sse2
.Lpick_copy_no_15:
    .quad copy_no_ntb_avx2, jcc.copy_no_ntb_avx2
    .quad copy_no_ntb_avx2, jcc.copy_no_ntb_avx2
    .quad copy_no_ntb_avx2, jcc.copy_no_ntb_avx2
    .quad copy_no_ntb_sse2, copy_no_ntb_sse2
    .quad copy_no_ntb_sse2, copy_no_ntb_sse2
.balign 8
pick_rules_copy_of:
    RULE STR_ZMM|STR_ERMS|STR_AMD|STR_FSRM|STR_FAST_REP|LARGE_L3_SHARE, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_of_0
    RULE STR_ZMM|STR_ERMS|STR_AMD|STR_FSRM|STR_FAST_REP|LARGE_L3_SHARE, F_L3_SHARE, -1, F_NONE, 0, .Lpick_copy_of_1
    RULE STR_ZMM|STR_ERMS|STR_AMD|STR_FSRM|STR_FAST_REP|LARGE_L3_SHARE, F_L2, -7, F_NONE, 0, .Lpick_copy_of_0
    RULE STR_ZMM|STR_ERMS|STR_AMD|STR_FSRM|STR_FAST_REP|LARGE_L3_SHARE, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_1
    RULE STR_ZMM|STR_ERMS|STR_AMD|STR_FAST_REP, F_L2, -5, F_NONE, 0, .Lpick_copy_of_2
    RULE STR_ZMM|STR_ERMS|STR_AMD|STR_FAST_REP, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_1
    RULE STR_ERMS|STR_AMD, F_L3, -1, F_NONE, 0, .Lpick_copy_of_2
    RULE STR_ERMS|STR_AMD, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_3
    RULE STR_AMD, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_3
    RULE STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL, F_L3, -1, F_NONE, 0, .Lpick_copy_of_4
    RULE STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL, F_L3_SHARE, 1, F_NONE, 0, .Lpick_copy_of_5
    RULE STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL, F_L2, -3, F_NONE, 0, .Lpick_copy_of_1
    RULE STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL, F_L2, -7, F_NONE, 0, .Lpick_copy_of_5
    RULE STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_1
    RULE STR_ZMM|STR_ERMS|LARGE_L3_SHARE, F_L2, -9, F_NONE, 0, .Lpick_copy_of_5
    RULE STR_ZMM|STR_ERMS|LARGE_L3_SHARE, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_1
    RULE N150_PROFILE, F_L3_SHARE, 0, F_NONE, 0, .Lpick_copy_of_6
    RULE N150_PROFILE, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_7
    RULE STR_AVX512|STR_ERMS|STR_FSRM, F_L3_SHARE, 3, F_NONE, 0, .Lpick_copy_of_5
    RULE STR_AVX512|STR_ZMM|STR_ERMS|STR_FSRM, F_L2, -4, F_NONE, 0, .Lpick_copy_of_1
    RULE STR_AVX512|STR_ERMS|STR_FSRM, F_L2, -4, F_NONE, 0, .Lpick_copy_of_8
    RULE STR_AVX512|STR_ERMS|STR_FSRM, F_L2, -7, F_NONE, 0, .Lpick_copy_of_5
    RULE STR_AVX512|STR_ZMM|STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_1
    RULE STR_AVX512|STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_8
    RULE STR_ERMS|STR_FSRM, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_of_9
    RULE STR_ZMM|STR_ERMS|STR_FSRM, F_L2, 0, F_NONE, 0, .Lpick_copy_of_1
    RULE STR_ERMS|STR_FSRM, F_L2, 0, F_NONE, 0, .Lpick_copy_of_8
    RULE STR_ERMS|STR_FSRM, F_NONE, 12, F_NONE, 0, .Lpick_copy_of_5
    RULE STR_ZMM|STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_1
    RULE STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_8
    RULE STR_AVX512|STR_ERMS|STR_L3_INCL, F_NONE, 11, F_NONE, 0, .Lpick_copy_of_10
    RULE STR_AVX512|STR_ERMS|STR_L3_INCL, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_11
    RULE STR_AVX512|STR_ERMS, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_10
    RULE STR_AVX512|STR_L3_INCL, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_of_12
    RULE STR_AVX512|STR_L3_INCL, F_L3_SHARE, -1, F_NONE, 0, .Lpick_copy_of_11
    RULE STR_AVX512, F_L3_SHARE, -1, F_NONE, 0, .Lpick_copy_of_11
    RULE STR_AVX512, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_11
    RULE STR_ERMS|STR_L3_INCL, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_13
    RULE STR_ERMS, F_L3, -1, F_NONE, 0, .Lpick_copy_of_14
    RULE STR_ERMS, F_L2, -6, F_NONE, 0, .Lpick_copy_of_13
    RULE STR_ERMS, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_15
    RULE STR_L3_INCL, F_NONE, 22, F_NONE, 0, .Lpick_copy_of_15
    RULE 0, F_NONE, 22, F_NONE, 0, .Lpick_copy_of_14
    RULE 0, F_NONE, 20, F_NONE, 0, .Lpick_copy_of_15
    RULE 0, F_NONE, 0, F_NONE, 0, .Lpick_copy_of_15
.Lpick_copy_of_0:
    .quad copy_of_rep_evex512, copy_of_rep_evex512
    .quad copy_of_rep_evex512, copy_of_rep_evex512
    .quad copy_of_rep_evex512, copy_of_rep_evex512
    .quad copy_of_rep_evex512, copy_of_rep_evex512
    .quad copy_of_rep_evex512, copy_of_rep_evex512
.Lpick_copy_of_1:
    .quad copy_of_loop_evex512, copy_of_loop_evex512
    .quad copy_of_loop_evex512, copy_of_loop_evex512
    .quad copy_of_loop_evex512, copy_of_loop_evex512
    .quad copy_of_loop_evex512, copy_of_loop_evex512
    .quad copy_of_loop_evex512, copy_of_loop_evex512
.Lpick_copy_of_2:
    .quad copy_of_rep_evex512, copy_of_rep_evex512
    .quad copy_of_rep_evex, copy_of_rep_evex
    .quad copy_of_rep_avx2, copy_of_rep_avx2
    .quad copy_of_rep_sse2, copy_of_rep_sse2
    .quad copy_of_rep_sse2, copy_of_rep_sse2
.Lpick_copy_of_3:
    .quad copy_of_loop_evex, copy_of_loop_evex
    .quad copy_of_loop_evex, copy_of_loop_evex
    .quad copy_of_loop_avx2, copy_of_loop_avx2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
.Lpick_copy_of_4:
    .quad copy_of_nt_evex512, copy_of_nt_evex512
    .quad copy_of_nt_evex512, copy_of_nt_evex512
    .quad copy_of_nt_evex512, copy_of_nt_evex512
    .quad copy_of_nt_evex512, copy_of_nt_evex512
    .quad copy_of_nt_evex512, copy_of_nt_evex512
.Lpick_copy_of_5:
    .quad copy_of_rep_evex512, copy_of_rep_evex512
    .quad copy_of_rep_evex, jcc.copy_of_rep_evex
    .quad copy_of_rep_avx2, jcc.copy_of_rep_avx2
    .quad copy_of_rep_sse2, copy_of_rep_sse2
    .quad copy_of_rep_sse2, copy_of_rep_sse2
.Lpick_copy_of_6:
    .quad copy_of_nt_avx2, copy_of_nt_avx2
    .quad copy_of_nt_avx2, copy_of_nt_avx2
    .quad copy_of_nt_avx2, copy_of_nt_avx2
    .quad copy_of_nt_avx2, copy_of_nt_avx2
    .quad copy_of_nt_avx2, copy_of_nt_avx2
.Lpick_copy_of_7:
    .quad copy_of_loop_sse2, copy_of_loop_sse2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
.Lpick_copy_of_8:
    .quad copy_of_loop_evex512, copy_of_loop_evex512
    .quad copy_of_loop_evex, jcc.copy_of_loop_evex
    .quad copy_of_loop_avx2, jcc.copy_of_loop_avx2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
.Lpick_copy_of_9:
    .quad copy_of_nt_evex512, jcc.copy_of_nt_evex512
    .quad copy_of_nt_evex512, jcc.copy_of_nt_evex512
    .quad copy_of_nt_avx2, jcc.copy_of_nt_avx2
    .quad copy_of_nt_sse2, copy_of_nt_sse2
    .quad copy_of_nt_sse2, copy_of_nt_sse2
.Lpick_copy_of_10:
    .quad copy_of_rep_evex512, copy_of_rep_evex512
    .quad copy_of_rep_evex, jcc.copy_of_rep_evex
    .quad copy_of_rep_evex, jcc.copy_of_rep_evex
    .quad copy_of_rep_evex, jcc.copy_of_rep_evex
    .quad copy_of_rep_evex, jcc.copy_of_rep_evex
.Lpick_copy_of_11:
    .quad copy_of_loop_evex512, copy_of_loop_evex512
    .quad copy_of_loop_evex, jcc.copy_of_loop_evex
    .quad copy_of_loop_evex, jcc.copy_of_loop_evex
    .quad copy_of_loop_evex, jcc.copy_of_loop_evex
    .quad copy_of_loop_evex, jcc.copy_of_loop_evex
.Lpick_copy_of_12:
    .quad copy_of_nt_evex512, jcc.copy_of_nt_evex512
    .quad copy_of_nt_evex512, jcc.copy_of_nt_evex512
    .quad copy_of_nt_evex512, jcc.copy_of_nt_evex512
    .quad copy_of_nt_evex512, jcc.copy_of_nt_evex512
    .quad copy_of_nt_evex512, jcc.copy_of_nt_evex512
.Lpick_copy_of_13:
    .quad copy_of_rep_avx2, jcc.copy_of_rep_avx2
    .quad copy_of_rep_avx2, jcc.copy_of_rep_avx2
    .quad copy_of_rep_avx2, jcc.copy_of_rep_avx2
    .quad copy_of_rep_sse2, copy_of_rep_sse2
    .quad copy_of_rep_sse2, copy_of_rep_sse2
.Lpick_copy_of_14:
    .quad copy_of_nt_avx2, jcc.copy_of_nt_avx2
    .quad copy_of_nt_avx2, jcc.copy_of_nt_avx2
    .quad copy_of_nt_avx2, jcc.copy_of_nt_avx2
    .quad copy_of_nt_sse2, copy_of_nt_sse2
    .quad copy_of_nt_sse2, copy_of_nt_sse2
.Lpick_copy_of_15:
    .quad copy_of_loop_avx2, jcc.copy_of_loop_avx2
    .quad copy_of_loop_avx2, jcc.copy_of_loop_avx2
    .quad copy_of_loop_avx2, jcc.copy_of_loop_avx2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
    .quad copy_of_loop_sse2, copy_of_loop_sse2
.balign 8
pick_rules_copy_ob:
    RULE STR_ZMM|STR_AMD|STR_FAST_REP, F_NONE, 0, F_NONE, 0, .Lpick_copy_ob_0
    RULE STR_AMD, F_NONE, 0, F_NONE, 0, .Lpick_copy_ob_1
    RULE STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL, F_L3, -2, F_NONE, 0, .Lpick_copy_ob_2
    RULE N150_PROFILE, F_L3_SHARE, 0, F_NONE, 0, .Lpick_copy_ob_3
    RULE N150_PROFILE, F_NONE, 0, F_NONE, 0, .Lpick_copy_ob_4
    RULE STR_ZMM, F_NONE, 0, F_NONE, 0, .Lpick_copy_ob_0
    RULE STR_AVX512|STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_ob_5
    RULE STR_ERMS|STR_FSRM, F_L3_SHARE, 2, F_NONE, 0, .Lpick_copy_ob_6
    RULE STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_copy_ob_5
    RULE 0, F_NONE, 0, F_NONE, 0, .Lpick_copy_ob_5
.Lpick_copy_ob_0:
    .quad copy_ob_loop_evex512, copy_ob_loop_evex512
    .quad copy_ob_loop_evex512, copy_ob_loop_evex512
    .quad copy_ob_loop_evex512, copy_ob_loop_evex512
    .quad copy_ob_loop_evex512, copy_ob_loop_evex512
    .quad copy_ob_loop_evex512, copy_ob_loop_evex512
.Lpick_copy_ob_1:
    .quad copy_ob_loop_evex, copy_ob_loop_evex
    .quad copy_ob_loop_evex, copy_ob_loop_evex
    .quad copy_ob_loop_avx2, copy_ob_loop_avx2
    .quad copy_ob_loop_sse2, copy_ob_loop_sse2
    .quad copy_ob_loop_sse2, copy_ob_loop_sse2
.Lpick_copy_ob_2:
    .quad copy_ob_nt_evex512, copy_ob_nt_evex512
    .quad copy_ob_nt_evex512, copy_ob_nt_evex512
    .quad copy_ob_nt_evex512, copy_ob_nt_evex512
    .quad copy_ob_nt_evex512, copy_ob_nt_evex512
    .quad copy_ob_nt_evex512, copy_ob_nt_evex512
.Lpick_copy_ob_3:
    .quad copy_ob_nt_avx2, copy_ob_nt_avx2
    .quad copy_ob_nt_avx2, copy_ob_nt_avx2
    .quad copy_ob_nt_avx2, copy_ob_nt_avx2
    .quad copy_ob_nt_avx2, copy_ob_nt_avx2
    .quad copy_ob_nt_avx2, copy_ob_nt_avx2
.Lpick_copy_ob_4:
    .quad copy_ob_loop_sse2, copy_ob_loop_sse2
    .quad copy_ob_loop_sse2, copy_ob_loop_sse2
    .quad copy_ob_loop_sse2, copy_ob_loop_sse2
    .quad copy_ob_loop_sse2, copy_ob_loop_sse2
    .quad copy_ob_loop_sse2, copy_ob_loop_sse2
.Lpick_copy_ob_5:
    .quad copy_ob_loop_evex512, copy_ob_loop_evex512
    .quad copy_ob_loop_evex, jcc.copy_ob_loop_evex
    .quad copy_ob_loop_avx2, jcc.copy_ob_loop_avx2
    .quad copy_ob_loop_sse2, copy_ob_loop_sse2
    .quad copy_ob_loop_sse2, copy_ob_loop_sse2
.Lpick_copy_ob_6:
    .quad copy_ob_nt_evex512, jcc.copy_ob_nt_evex512
    .quad copy_ob_nt_evex512, jcc.copy_ob_nt_evex512
    .quad copy_ob_nt_avx2, jcc.copy_ob_nt_avx2
    .quad copy_ob_nt_sse2, copy_ob_nt_sse2
    .quad copy_ob_nt_sse2, copy_ob_nt_sse2
.balign 8
pick_rules_fill:
    RULE STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL, F_L3, -2, F_NONE, 0, .Lpick_fill_0
    RULE STR_ERMS|STR_AMD|STR_FSRM|STR_FAST_REP, F_L2, 0, F_NONE, 12, .Lpick_fill_1
    RULE STR_ERMS|STR_AMD|STR_FSRM, F_NONE, 12, F_NONE, 0, .Lpick_fill_2
    RULE STR_ERMS|STR_AMD|STR_FSRM, F_L3, -1, F_NONE, 0, .Lpick_fill_3
    RULE STR_ERMS|STR_AMD|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_fill_2
    RULE STR_AVX512|STR_ERMS|STR_FSRM, F_L3_SHARE, 2, F_NONE, 0, .Lpick_fill_4
    RULE STR_AVX512|STR_ERMS|STR_FSRM, F_L3_SHARE, -2, F_NONE, 0, .Lpick_fill_1
    RULE STR_AVX512|STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_fill_1
    RULE STR_ERMS|STR_FSRM|N150_PROFILE, F_L2, -6, F_NONE, 22, .Lpick_fill_5
    RULE STR_ERMS|STR_FSRM|N150_PROFILE, F_L2, -6, F_NONE, 0, .Lpick_fill_1
    RULE STR_ERMS|STR_FSRM|N150_PROFILE, F_NONE, 0, F_NONE, 0, .Lpick_fill_6
    RULE STR_ERMS|STR_FSRM, F_L2, -6, F_NONE, 22, .Lpick_fill_5
    RULE STR_ERMS|STR_FSRM, F_L2, -6, F_NONE, 0, .Lpick_fill_1
    RULE STR_ERMS|STR_FSRM, F_NONE, 12, F_NONE, 0, .Lpick_fill_1
    RULE STR_ERMS|STR_FSRM, F_NONE, 0, F_NONE, 0, .Lpick_fill_6
    RULE STR_ERMS|STR_AMD|STR_FZRM, F_L3_SHARE, 2, F_NONE, 0, .Lpick_fill_7
    RULE STR_ERMS|STR_FZRM, F_L3_SHARE, 2, F_NONE, 0, .Lpick_fill_8
    RULE STR_ERMS|STR_FZRM, F_L3_SHARE, -2, F_NONE, 0, .Lpick_fill_1
    RULE STR_ERMS|STR_AMD|STR_FZRM, F_L2, -3, F_NONE, 0, .Lpick_fill_2
    RULE STR_ERMS|STR_FZRM, F_L2, -3, F_NONE, 0, .Lpick_fill_9
    RULE STR_ERMS|STR_FZRM, F_NONE, 12, F_NONE, 0, .Lpick_fill_1
    RULE STR_ERMS|STR_AMD|STR_FZRM, F_L3, -1, F_NONE, 0, .Lpick_fill_3
    RULE STR_ERMS|STR_AMD|STR_FZRM, F_NONE, 0, F_NONE, 0, .Lpick_fill_2
    RULE STR_AVX512|STR_ERMS|STR_FZRM, F_NONE, 0, F_NONE, 0, .Lpick_fill_10
    RULE STR_ERMS|STR_FZRM, F_L2, -6, F_NONE, 0, .Lpick_fill_1
    RULE STR_ERMS|STR_FZRM, F_NONE, 0, F_NONE, 0, .Lpick_fill_6
    RULE STR_ERMS|STR_AMD, F_L3, -1, F_NONE, 0, .Lpick_fill_3
    RULE STR_AMD, F_L3, -1, F_NONE, 0, .Lpick_fill_2
    RULE STR_AMD, F_NONE, 0, F_NONE, 0, .Lpick_fill_2
    RULE STR_AVX512|STR_ERMS, F_L3_SHARE, 2, F_NONE, 0, .Lpick_fill_4
    RULE STR_AVX512|STR_ERMS, F_L3_SHARE, -2, F_NONE, 0, .Lpick_fill_1
    RULE STR_AVX512|STR_ERMS, F_NONE, 0, F_NONE, 0, .Lpick_fill_10
    RULE STR_AVX512|STR_L3_INCL, F_L3_SHARE, 2, F_NONE, 0, .Lpick_fill_4
    RULE STR_AVX512|STR_L3_INCL, F_L3_SHARE, 0, F_NONE, 0, .Lpick_fill_10
    RULE STR_AVX512, F_L3_SHARE, 0, F_NONE, 0, .Lpick_fill_4
    RULE STR_AVX512, F_NONE, 0, F_NONE, 0, .Lpick_fill_10
    RULE STR_ERMS, F_L2, -6, F_NONE, 22, .Lpick_fill_5
    RULE STR_ERMS, F_L2, -6, F_NONE, 0, .Lpick_fill_1
    RULE STR_ERMS, F_NONE, 0, F_NONE, 0, .Lpick_fill_6
    RULE 0, F_L1, 3, F_L3_SHARE, 1, .Lpick_fill_5
    RULE 0, F_L1, 3, F_NONE, 0, .Lpick_fill_6
    RULE 0, F_NONE, 0, F_NONE, 0, .Lpick_fill_6
.Lpick_fill_0:
    .quad fill_nt_evex512, fill_nt_evex512
    .quad fill_nt_evex512, fill_nt_evex512
    .quad fill_nt_evex512, fill_nt_evex512
    .quad fill_nt_evex512, fill_nt_evex512
    .quad fill_nt_evex512, fill_nt_evex512
.Lpick_fill_1:
    .quad fill_rep, jcc.fill_rep
    .quad fill_rep, jcc.fill_rep
    .quad fill_rep, jcc.fill_rep
    .quad fill_rep, jcc.fill_rep
    .quad fill_rep, jcc.fill_rep
.Lpick_fill_2:
    .quad fill_loop_evex512, fill_loop_evex512
    .quad fill_loop_evex, fill_loop_evex
    .quad fill_loop_avx2, fill_loop_avx2
    .quad fill_loop_sse42, fill_loop_sse42
    .quad fill_loop_sse2, fill_loop_sse2
.Lpick_fill_3:
    .quad fill_rep, fill_rep
    .quad fill_rep, fill_rep
    .quad fill_rep, fill_rep
    .quad fill_rep, fill_rep
    .quad fill_rep, fill_rep
.Lpick_fill_4:
    .quad fill_nt_evex512, jcc.fill_nt_evex512
    .quad fill_nt_evex512, jcc.fill_nt_evex512
    .quad fill_nt_evex512, jcc.fill_nt_evex512
    .quad fill_nt_evex512, jcc.fill_nt_evex512
    .quad fill_nt_evex512, jcc.fill_nt_evex512
.Lpick_fill_5:
    .quad fill_nt_avx2, jcc.fill_nt_avx2
    .quad fill_nt_avx2, jcc.fill_nt_avx2
    .quad fill_nt_avx2, jcc.fill_nt_avx2
    .quad fill_nt_sse42, fill_nt_sse42
    .quad fill_nt_sse2, fill_nt_sse2
.Lpick_fill_6:
    .quad fill_loop_avx2, jcc.fill_loop_avx2
    .quad fill_loop_avx2, jcc.fill_loop_avx2
    .quad fill_loop_avx2, jcc.fill_loop_avx2
    .quad fill_loop_sse42, fill_loop_sse42
    .quad fill_loop_sse2, fill_loop_sse2
.Lpick_fill_7:
    .quad fill_nt_evex512, fill_nt_evex512
    .quad fill_nt_evex512, fill_nt_evex512
    .quad fill_nt_avx2, fill_nt_avx2
    .quad fill_nt_sse42, fill_nt_sse42
    .quad fill_nt_sse2, fill_nt_sse2
.Lpick_fill_8:
    .quad fill_nt_evex512, jcc.fill_nt_evex512
    .quad fill_nt_evex512, jcc.fill_nt_evex512
    .quad fill_nt_avx2, jcc.fill_nt_avx2
    .quad fill_nt_sse42, fill_nt_sse42
    .quad fill_nt_sse2, fill_nt_sse2
.Lpick_fill_9:
    .quad fill_loop_evex512, fill_loop_evex512
    .quad fill_loop_evex, jcc.fill_loop_evex
    .quad fill_loop_avx2, jcc.fill_loop_avx2
    .quad fill_loop_sse42, fill_loop_sse42
    .quad fill_loop_sse2, fill_loop_sse2
.Lpick_fill_10:
    .quad fill_loop_evex512, fill_loop_evex512
    .quad fill_loop_evex, jcc.fill_loop_evex
    .quad fill_loop_evex, jcc.fill_loop_evex
    .quad fill_loop_evex, jcc.fill_loop_evex
    .quad fill_loop_evex, jcc.fill_loop_evex
.balign 8
pick_rules_chr:
    RULE STR_ZMM|STR_ERMS|STR_FSRM|STR_L3_INCL, F_NONE, 0, F_NONE, 0, .Lpick_chr_0
    RULE STR_AVX512|STR_AMD|STR_FAST_REP, F_L3, -1, F_NONE, 0, .Lpick_chr_1
    RULE STR_AVX512|STR_AMD|STR_FAST_REP, F_NONE, 0, F_NONE, 0, .Lpick_chr_0
    RULE STR_AVX512|STR_AMD, F_NONE, 21, F_NONE, 0, .Lpick_chr_1
    RULE STR_AVX512|STR_AMD, F_NONE, 0, F_NONE, 0, .Lpick_chr_0
    RULE STR_AVX512, F_L3, -1, F_NONE, 0, .Lpick_chr_1
    RULE STR_AVX512, F_NONE, 0, F_NONE, 0, .Lpick_chr_0
    RULE 0, F_NONE, 0, F_NONE, 0, .Lpick_chr_2
.Lpick_chr_0:
    .quad chr_loop_evex512, jcc.chr_loop_evex512
    .quad chr_loop_evex512, jcc.chr_loop_evex512
    .quad chr_loop_evex512, jcc.chr_loop_evex512
    .quad chr_loop_evex512, jcc.chr_loop_evex512
    .quad chr_loop_evex512, jcc.chr_loop_evex512
.Lpick_chr_1:
    .quad chr_loop_evex, jcc.chr_loop_evex
    .quad chr_loop_evex, jcc.chr_loop_evex
    .quad chr_loop_evex, jcc.chr_loop_evex
    .quad chr_loop_evex, jcc.chr_loop_evex
    .quad chr_loop_evex, jcc.chr_loop_evex
.Lpick_chr_2:
    .quad chr_loop_avx2, jcc.chr_loop_avx2
    .quad chr_loop_avx2, jcc.chr_loop_avx2
    .quad chr_loop_avx2, jcc.chr_loop_avx2
    .quad chr_loop_sse2, chr_loop_sse2
    .quad chr_loop_sse2, chr_loop_sse2
.popsection
