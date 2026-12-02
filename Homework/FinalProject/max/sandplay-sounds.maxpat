{
 "patcher": {
  "fileversion": 1,
  "appversion": {
   "major": 8,
   "minor": 5,
   "revision": 0,
   "architecture": "x64",
   "modernui": 1
  },
  "classnamespace": "box",
  "rect": [
   40,
   60,
   1580,
   920
  ],
  "default_fontsize": 12.0,
  "default_fontname": "Arial",
  "gridsize": [
   15.0,
   15.0
  ],
  "boxes": [
   {
    "box": {
     "id": "c0",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      30,
      12,
      1100,
      20
     ],
     "text": "沙盘声音: 每个沙具一块，最下面一排是互动。声音文件和这个 patch 放在同一个文件夹（换声音: 用同样的文件名替换）。人物 person 走 Lyria，不在这里。"
    }
   },
   {
    "box": {
     "id": "recv",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      30,
      40,
      119,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "udpreceive 7400"
    }
   },
   {
    "box": {
     "id": "route",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 17,
     "patching_rect": [
      30,
      75,
      2086,
      22
     ],
     "outlettype": [
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      ""
     ],
     "text": "route /object/tree/count /object/tree/together /object/house/count /object/bridge/count /object/animal2/count /object/well/count /object/well/on /object/duck/count /object/duck/on /object/animal/count /object/animal/on /object/animal3/count /object/animal3/on /thing/count /thing/on /person/count"
    }
   },
   {
    "box": {
     "id": "dac",
     "maxclass": "ezdac~",
     "numinlets": 2,
     "numoutlets": 0,
     "patching_rect": [
      30,
      1310,
      45,
      45
     ]
    }
   },
   {
    "box": {
     "id": "cd",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      82,
      1322,
      120,
      20
     ],
     "text": "← 点喇叭开声音"
    }
   },
   {
    "box": {
     "id": "t_gt",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      150,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "t_pak",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      180,
      63,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "pak 0 0"
    }
   },
   {
    "box": {
     "id": "t_expr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      210,
      210,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "expr ($i1 > 0) && ($i2 == 0)"
    }
   },
   {
    "box": {
     "id": "Ltree_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      30,
      250,
      280,
      20
     ],
     "text": "树 tree（单棵）: 树叶声"
    }
   },
   {
    "box": {
     "id": "Ltree_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      30,
      275,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Ltree_tc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      64,
      279,
      100,
      20
     ],
     "text": "← 点这里试听"
    }
   },
   {
    "box": {
     "id": "Ltree_sel",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      30,
      315,
      49,
      22
     ],
     "outlettype": [
      "bang",
      ""
     ],
     "text": "sel 1"
    }
   },
   {
    "box": {
     "id": "Ltree_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      345,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Ltree_ld",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      80,
      315,
      168,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess open tree.wav"
    }
   },
   {
    "box": {
     "id": "Ltree_lp",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      80,
      345,
      119,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess loop 1"
    }
   },
   {
    "box": {
     "id": "Ltree_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      30,
      380,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Ltree_vol",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      170,
      380,
      56,
      22
     ],
     "outlettype": [
      "float"
     ],
     "text": "* 1.00"
    }
   },
   {
    "box": {
     "id": "Ltree_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      230,
      381,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Ltree_ramp",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      170,
      410,
      63,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "$1 1500"
    }
   },
   {
    "box": {
     "id": "Ltree_line",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      170,
      440,
      49,
      22
     ],
     "outlettype": [
      "signal",
      "bang"
     ],
     "text": "line~"
    }
   },
   {
    "box": {
     "id": "Ltree_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      475,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Ltree_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      90,
      475,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Lforest_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      330,
      250,
      280,
      20
     ],
     "text": "森林（两棵 tree 靠在一起）: 林间风声"
    }
   },
   {
    "box": {
     "id": "Lforest_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      330,
      275,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Lforest_tc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      364,
      279,
      100,
      20
     ],
     "text": "← 点这里试听"
    }
   },
   {
    "box": {
     "id": "Lforest_sel",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      330,
      315,
      49,
      22
     ],
     "outlettype": [
      "bang",
      ""
     ],
     "text": "sel 1"
    }
   },
   {
    "box": {
     "id": "Lforest_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      330,
      345,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Lforest_ld",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      380,
      315,
      182,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess open forest.wav"
    }
   },
   {
    "box": {
     "id": "Lforest_lp",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      380,
      345,
      119,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess loop 1"
    }
   },
   {
    "box": {
     "id": "Lforest_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      330,
      380,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Lforest_vol",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      470,
      380,
      56,
      22
     ],
     "outlettype": [
      "float"
     ],
     "text": "* 1.00"
    }
   },
   {
    "box": {
     "id": "Lforest_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      530,
      381,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Lforest_ramp",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      470,
      410,
      63,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "$1 1500"
    }
   },
   {
    "box": {
     "id": "Lforest_line",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      470,
      440,
      49,
      22
     ],
     "outlettype": [
      "signal",
      "bang"
     ],
     "text": "line~"
    }
   },
   {
    "box": {
     "id": "Lforest_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      330,
      475,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Lforest_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      390,
      475,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Lhouse_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      630,
      250,
      280,
      20
     ],
     "text": "房子 house: 铁皮屋顶上的雨"
    }
   },
   {
    "box": {
     "id": "Lhouse_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      630,
      275,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Lhouse_tc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      664,
      279,
      100,
      20
     ],
     "text": "← 点这里试听"
    }
   },
   {
    "box": {
     "id": "Lhouse_sel",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      630,
      315,
      49,
      22
     ],
     "outlettype": [
      "bang",
      ""
     ],
     "text": "sel 1"
    }
   },
   {
    "box": {
     "id": "Lhouse_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      630,
      345,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Lhouse_ld",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      680,
      315,
      175,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess open house.wav"
    }
   },
   {
    "box": {
     "id": "Lhouse_lp",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      680,
      345,
      119,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess loop 1"
    }
   },
   {
    "box": {
     "id": "Lhouse_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      630,
      380,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Lhouse_vol",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      770,
      380,
      56,
      22
     ],
     "outlettype": [
      "float"
     ],
     "text": "* 0.80"
    }
   },
   {
    "box": {
     "id": "Lhouse_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      830,
      381,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Lhouse_ramp",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      770,
      410,
      63,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "$1 1500"
    }
   },
   {
    "box": {
     "id": "Lhouse_line",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      770,
      440,
      49,
      22
     ],
     "outlettype": [
      "signal",
      "bang"
     ],
     "text": "line~"
    }
   },
   {
    "box": {
     "id": "Lhouse_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      630,
      475,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Lhouse_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      690,
      475,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Lhouse_gt",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      780,
      278,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Lbridge_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      930,
      250,
      280,
      20
     ],
     "text": "桥 bridge: 流水声"
    }
   },
   {
    "box": {
     "id": "Lbridge_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      930,
      275,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Lbridge_tc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      964,
      279,
      100,
      20
     ],
     "text": "← 点这里试听"
    }
   },
   {
    "box": {
     "id": "Lbridge_sel",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      930,
      315,
      49,
      22
     ],
     "outlettype": [
      "bang",
      ""
     ],
     "text": "sel 1"
    }
   },
   {
    "box": {
     "id": "Lbridge_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      930,
      345,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Lbridge_ld",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      980,
      315,
      182,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess open bridge.wav"
    }
   },
   {
    "box": {
     "id": "Lbridge_lp",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      980,
      345,
      119,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess loop 1"
    }
   },
   {
    "box": {
     "id": "Lbridge_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      930,
      380,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Lbridge_vol",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1070,
      380,
      56,
      22
     ],
     "outlettype": [
      "float"
     ],
     "text": "* 0.90"
    }
   },
   {
    "box": {
     "id": "Lbridge_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1130,
      381,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Lbridge_ramp",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1070,
      410,
      63,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "$1 1500"
    }
   },
   {
    "box": {
     "id": "Lbridge_line",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      1070,
      440,
      49,
      22
     ],
     "outlettype": [
      "signal",
      "bang"
     ],
     "text": "line~"
    }
   },
   {
    "box": {
     "id": "Lbridge_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      930,
      475,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Lbridge_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      990,
      475,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Lbridge_gt",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1080,
      278,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Lanimal2_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1230,
      250,
      280,
      20
     ],
     "text": "豹子 animal2: 夜晚虫鸣（暂代）"
    }
   },
   {
    "box": {
     "id": "Lanimal2_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1230,
      275,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Lanimal2_tc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1264,
      279,
      100,
      20
     ],
     "text": "← 点这里试听"
    }
   },
   {
    "box": {
     "id": "Lanimal2_sel",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      1230,
      315,
      49,
      22
     ],
     "outlettype": [
      "bang",
      ""
     ],
     "text": "sel 1"
    }
   },
   {
    "box": {
     "id": "Lanimal2_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1230,
      345,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Lanimal2_ld",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1280,
      315,
      189,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess open animal2.wav"
    }
   },
   {
    "box": {
     "id": "Lanimal2_lp",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1280,
      345,
      119,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess loop 1"
    }
   },
   {
    "box": {
     "id": "Lanimal2_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      1230,
      380,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Lanimal2_vol",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1370,
      380,
      56,
      22
     ],
     "outlettype": [
      "float"
     ],
     "text": "* 1.00"
    }
   },
   {
    "box": {
     "id": "Lanimal2_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1430,
      381,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Lanimal2_ramp",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1370,
      410,
      63,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "$1 1500"
    }
   },
   {
    "box": {
     "id": "Lanimal2_line",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      1370,
      440,
      49,
      22
     ],
     "outlettype": [
      "signal",
      "bang"
     ],
     "text": "line~"
    }
   },
   {
    "box": {
     "id": "Lanimal2_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1230,
      475,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Lanimal2_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1290,
      475,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Lanimal2_gt",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1380,
      278,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Ewell_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      30,
      530,
      280,
      20
     ],
     "text": "井 well: 水滴"
    }
   },
   {
    "box": {
     "id": "Ewell_t2",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      30,
      548,
      280,
      20
     ],
     "text": "出现时响一次，之后每 2–7 秒再响"
    }
   },
   {
    "box": {
     "id": "Ewell_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      90,
      605,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Ewell_metro",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      90,
      642,
      84,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "metro 2500"
    }
   },
   {
    "box": {
     "id": "Ewell_rint",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      180,
      672,
      91,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 4500"
    }
   },
   {
    "box": {
     "id": "Ewell_radd",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      180,
      702,
      56,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "+ 2500"
    }
   },
   {
    "box": {
     "id": "Ewell_play",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      30,
      672,
      28,
      28
     ],
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Ewell_pc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      62,
      676,
      50,
      20
     ],
     "text": "← 试听"
    }
   },
   {
    "box": {
     "id": "Ewell_pick",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      710,
      70,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 3"
    }
   },
   {
    "box": {
     "id": "Ewell_tbi",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      30,
      738,
      49,
      22
     ],
     "outlettype": [
      "bang",
      "int"
     ],
     "text": "t b i"
    }
   },
   {
    "box": {
     "id": "Ewell_spf",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      80,
      766,
      182,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "sprintf open well_%d.wav"
    }
   },
   {
    "box": {
     "id": "Ewell_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      766,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Ewell_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      30,
      796,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Ewell_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      826,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.8"
    }
   },
   {
    "box": {
     "id": "Ewell_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      100,
      826,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.8"
    }
   },
   {
    "box": {
     "id": "Ewell_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      170,
      827,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Ewell_gt",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      90,
      575,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Ewell_on",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      30,
      575,
      40,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "t b"
    }
   },
   {
    "box": {
     "id": "Educk_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      330,
      530,
      280,
      20
     ],
     "text": "鸭子 duck: 池塘蛙鸣（暂代）"
    }
   },
   {
    "box": {
     "id": "Educk_t2",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      330,
      548,
      280,
      20
     ],
     "text": "出现时响一次，之后每 5–12 秒再响"
    }
   },
   {
    "box": {
     "id": "Educk_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      390,
      605,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Educk_metro",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      390,
      642,
      84,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "metro 5000"
    }
   },
   {
    "box": {
     "id": "Educk_rint",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      480,
      672,
      91,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 7000"
    }
   },
   {
    "box": {
     "id": "Educk_radd",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      480,
      702,
      56,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "+ 5000"
    }
   },
   {
    "box": {
     "id": "Educk_play",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      330,
      672,
      28,
      28
     ],
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Educk_pc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      362,
      676,
      50,
      20
     ],
     "text": "← 试听"
    }
   },
   {
    "box": {
     "id": "Educk_pick",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      330,
      710,
      70,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 4"
    }
   },
   {
    "box": {
     "id": "Educk_tbi",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      330,
      738,
      49,
      22
     ],
     "outlettype": [
      "bang",
      "int"
     ],
     "text": "t b i"
    }
   },
   {
    "box": {
     "id": "Educk_spf",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      380,
      766,
      182,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "sprintf open duck_%d.wav"
    }
   },
   {
    "box": {
     "id": "Educk_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      330,
      766,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Educk_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      330,
      796,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Educk_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      330,
      826,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.8"
    }
   },
   {
    "box": {
     "id": "Educk_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      400,
      826,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.8"
    }
   },
   {
    "box": {
     "id": "Educk_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      470,
      827,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Educk_gt",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      390,
      575,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Educk_on",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      330,
      575,
      40,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "t b"
    }
   },
   {
    "box": {
     "id": "Eanimal_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      630,
      530,
      280,
      20
     ],
     "text": "白熊 animal: 风铃（暂代）"
    }
   },
   {
    "box": {
     "id": "Eanimal_t2",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      630,
      548,
      280,
      20
     ],
     "text": "出现时响一次，之后每 10–20 秒再响"
    }
   },
   {
    "box": {
     "id": "Eanimal_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      690,
      605,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Eanimal_metro",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      690,
      642,
      91,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "metro 10000"
    }
   },
   {
    "box": {
     "id": "Eanimal_rint",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      780,
      672,
      98,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 10000"
    }
   },
   {
    "box": {
     "id": "Eanimal_radd",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      780,
      702,
      63,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "+ 10000"
    }
   },
   {
    "box": {
     "id": "Eanimal_play",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      630,
      672,
      28,
      28
     ],
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Eanimal_pc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      662,
      676,
      50,
      20
     ],
     "text": "← 试听"
    }
   },
   {
    "box": {
     "id": "Eanimal_pick",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      630,
      710,
      70,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 3"
    }
   },
   {
    "box": {
     "id": "Eanimal_tbi",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      630,
      738,
      49,
      22
     ],
     "outlettype": [
      "bang",
      "int"
     ],
     "text": "t b i"
    }
   },
   {
    "box": {
     "id": "Eanimal_spf",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      680,
      766,
      196,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "sprintf open animal_%d.wav"
    }
   },
   {
    "box": {
     "id": "Eanimal_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      630,
      766,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Eanimal_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      630,
      796,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Eanimal_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      630,
      826,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.8"
    }
   },
   {
    "box": {
     "id": "Eanimal_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      700,
      826,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.8"
    }
   },
   {
    "box": {
     "id": "Eanimal_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      770,
      827,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Eanimal_gt",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      690,
      575,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Eanimal_on",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      630,
      575,
      40,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "t b"
    }
   },
   {
    "box": {
     "id": "Eanimal3_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      930,
      530,
      280,
      20
     ],
     "text": "大象 animal3: 远处低沉的雷（暂代）"
    }
   },
   {
    "box": {
     "id": "Eanimal3_t2",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      930,
      548,
      280,
      20
     ],
     "text": "出现时响一次，之后每 18–32 秒再响"
    }
   },
   {
    "box": {
     "id": "Eanimal3_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      990,
      605,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Eanimal3_metro",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      990,
      642,
      91,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "metro 18000"
    }
   },
   {
    "box": {
     "id": "Eanimal3_rint",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1080,
      672,
      98,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 14000"
    }
   },
   {
    "box": {
     "id": "Eanimal3_radd",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1080,
      702,
      63,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "+ 18000"
    }
   },
   {
    "box": {
     "id": "Eanimal3_play",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      930,
      672,
      28,
      28
     ],
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Eanimal3_pc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      962,
      676,
      50,
      20
     ],
     "text": "← 试听"
    }
   },
   {
    "box": {
     "id": "Eanimal3_pick",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      930,
      710,
      70,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 1"
    }
   },
   {
    "box": {
     "id": "Eanimal3_tbi",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      930,
      738,
      49,
      22
     ],
     "outlettype": [
      "bang",
      "int"
     ],
     "text": "t b i"
    }
   },
   {
    "box": {
     "id": "Eanimal3_spf",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      980,
      766,
      203,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "sprintf open animal3_%d.wav"
    }
   },
   {
    "box": {
     "id": "Eanimal3_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      930,
      766,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Eanimal3_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      930,
      796,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Eanimal3_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      930,
      826,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.6"
    }
   },
   {
    "box": {
     "id": "Eanimal3_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1000,
      826,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.6"
    }
   },
   {
    "box": {
     "id": "Eanimal3_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1070,
      827,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Eanimal3_gt",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      990,
      575,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Eanimal3_on",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      930,
      575,
      40,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "t b"
    }
   },
   {
    "box": {
     "id": "Ething_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1230,
      530,
      280,
      20
     ],
     "text": "没教过的东西 thing: 猫头鹰"
    }
   },
   {
    "box": {
     "id": "Ething_t2",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1230,
      548,
      280,
      20
     ],
     "text": "出现时响一次，之后每 6–14 秒再响"
    }
   },
   {
    "box": {
     "id": "Ething_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1290,
      605,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Ething_metro",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1290,
      642,
      84,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "metro 6000"
    }
   },
   {
    "box": {
     "id": "Ething_rint",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1380,
      672,
      91,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 8000"
    }
   },
   {
    "box": {
     "id": "Ething_radd",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1380,
      702,
      56,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "+ 6000"
    }
   },
   {
    "box": {
     "id": "Ething_play",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1230,
      672,
      28,
      28
     ],
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Ething_pc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1262,
      676,
      50,
      20
     ],
     "text": "← 试听"
    }
   },
   {
    "box": {
     "id": "Ething_pick",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1230,
      710,
      70,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 3"
    }
   },
   {
    "box": {
     "id": "Ething_tbi",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      1230,
      738,
      49,
      22
     ],
     "outlettype": [
      "bang",
      "int"
     ],
     "text": "t b i"
    }
   },
   {
    "box": {
     "id": "Ething_spf",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1280,
      766,
      189,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "sprintf open thing_%d.wav"
    }
   },
   {
    "box": {
     "id": "Ething_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1230,
      766,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Ething_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      1230,
      796,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Ething_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1230,
      826,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.8"
    }
   },
   {
    "box": {
     "id": "Ething_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1300,
      826,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.8"
    }
   },
   {
    "box": {
     "id": "Ething_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1370,
      827,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Ething_gt",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1290,
      575,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Ething_on",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1230,
      575,
      40,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "t b"
    }
   },
   {
    "box": {
     "id": "c3",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      30,
      868,
      500,
      20
     ],
     "text": "—— 互动: 下面这些只有几种沙具同时在桌上时才响 ——"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_pak",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      920,
      63,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "pak 0 0"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_expr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      950,
      161,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "expr ($i1 + $i2) >= 2"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_gt0",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      890,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_gt1",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      85,
      890,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      30,
      980,
      280,
      20
     ],
     "text": "井 + 桥 同时在: 下起小雨"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      30,
      1005,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Ttogether_water_tc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      64,
      1009,
      100,
      20
     ],
     "text": "← 点这里试听"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_sel",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      30,
      1045,
      49,
      22
     ],
     "outlettype": [
      "bang",
      ""
     ],
     "text": "sel 1"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      1075,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_ld",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      80,
      1045,
      238,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess open together_water.wav"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_lp",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      80,
      1075,
      119,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess loop 1"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      30,
      1110,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_vol",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      170,
      1110,
      56,
      22
     ],
     "outlettype": [
      "float"
     ],
     "text": "* 0.90"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      230,
      1111,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_ramp",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      170,
      1140,
      63,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "$1 1500"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_line",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      170,
      1170,
      49,
      22
     ],
     "outlettype": [
      "signal",
      "bang"
     ],
     "text": "line~"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      30,
      1205,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Ttogether_water_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      90,
      1205,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_pak",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      490,
      920,
      63,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "pak 0 0"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_expr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      490,
      950,
      161,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "expr ($i1 + $i2) >= 2"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_gt0",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      490,
      890,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_gt1",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      545,
      890,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      490,
      980,
      280,
      20
     ],
     "text": "房子 + 人 同时在: 傍晚虫鸣（有人在家）"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      490,
      1005,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Ttogether_home_tc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      524,
      1009,
      100,
      20
     ],
     "text": "← 点这里试听"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_sel",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      490,
      1045,
      49,
      22
     ],
     "outlettype": [
      "bang",
      ""
     ],
     "text": "sel 1"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      490,
      1075,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_ld",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      540,
      1045,
      231,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess open together_home.wav"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_lp",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      540,
      1075,
      119,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "loadmess loop 1"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      490,
      1110,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_vol",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      630,
      1110,
      56,
      22
     ],
     "outlettype": [
      "float"
     ],
     "text": "* 1.00"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      690,
      1111,
      60,
      20
     ],
     "text": "← 音量"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_ramp",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      630,
      1140,
      63,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "$1 1500"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_line",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 2,
     "patching_rect": [
      630,
      1170,
      49,
      22
     ],
     "outlettype": [
      "signal",
      "bang"
     ],
     "text": "line~"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      490,
      1205,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Ttogether_home_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      550,
      1205,
      40,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_pak",
     "maxclass": "newobj",
     "numinlets": 4,
     "numoutlets": 1,
     "patching_rect": [
      950,
      920,
      91,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "pak 0 0 0 0"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_expr",
     "maxclass": "newobj",
     "numinlets": 4,
     "numoutlets": 1,
     "patching_rect": [
      950,
      950,
      245,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "expr ($i1 + $i2 + $i3 + $i4) >= 2"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_gt0",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      950,
      890,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_gt1",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1005,
      890,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_gt2",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1060,
      890,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_gt3",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1115,
      890,
      40,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "> 0"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_t",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      950,
      980,
      280,
      20
     ],
     "text": "动物有两种以上同时在: 远处的狗叫回应"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_t2",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      950,
      998,
      280,
      20
     ],
     "text": "出现时响一次，之后每 9–21 秒再响"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_tog",
     "maxclass": "toggle",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1010,
      1055,
      28,
      28
     ],
     "outlettype": [
      "int"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_metro",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1010,
      1092,
      84,
      22
     ],
     "outlettype": [
      "bang"
     ],
     "text": "metro 9000"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_rint",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100,
      1122,
      98,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 12000"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_radd",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1100,
      1152,
      56,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "+ 9000"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_play",
     "maxclass": "button",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      950,
      1122,
      28,
      28
     ],
     "outlettype": [
      "bang"
     ],
     "parameter_enable": 0
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_pc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      982,
      1126,
      50,
      20
     ],
     "text": "← 试听"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_pick",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      950,
      1160,
      70,
      22
     ],
     "outlettype": [
      "int"
     ],
     "text": "random 4"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_tbi",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 2,
     "patching_rect": [
      950,
      1188,
      49,
      22
     ],
     "outlettype": [
      "bang",
      "int"
     ],
     "text": "t b i"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_spf",
     "maxclass": "newobj",
     "numinlets": 1,
     "numoutlets": 1,
     "patching_rect": [
      1000,
      1216,
      266,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "sprintf open together_animals_%d.wav"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_one",
     "maxclass": "message",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      950,
      1216,
      32,
      22
     ],
     "outlettype": [
      ""
     ],
     "text": "1"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_sf",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 3,
     "patching_rect": [
      950,
      1246,
      77,
      22
     ],
     "outlettype": [
      "signal",
      "signal",
      "bang"
     ],
     "text": "sfplay~ 2"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_ml",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      950,
      1276,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.8"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_mr",
     "maxclass": "newobj",
     "numinlets": 2,
     "numoutlets": 1,
     "patching_rect": [
      1020,
      1276,
      56,
      22
     ],
     "outlettype": [
      "signal"
     ],
     "text": "*~ 0.8"
    }
   },
   {
    "box": {
     "id": "Ttogether_animals_vc",
     "maxclass": "comment",
     "numinlets": 1,
     "numoutlets": 0,
     "patching_rect": [
      1090,
      1277,
      60,
      20
     ],
     "text": "← 音量"
    }
   }
  ],
  "lines": [
   {
    "patchline": {
     "source": [
      "recv",
      0
     ],
     "destination": [
      "route",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      0
     ],
     "destination": [
      "t_gt",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "t_gt",
      0
     ],
     "destination": [
      "t_pak",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      1
     ],
     "destination": [
      "t_pak",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "t_pak",
      0
     ],
     "destination": [
      "t_expr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_tog",
      0
     ],
     "destination": [
      "Ltree_sel",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_sel",
      0
     ],
     "destination": [
      "Ltree_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_one",
      0
     ],
     "destination": [
      "Ltree_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_ld",
      0
     ],
     "destination": [
      "Ltree_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_lp",
      0
     ],
     "destination": [
      "Ltree_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_tog",
      0
     ],
     "destination": [
      "Ltree_vol",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_vol",
      0
     ],
     "destination": [
      "Ltree_ramp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_ramp",
      0
     ],
     "destination": [
      "Ltree_line",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_sf",
      0
     ],
     "destination": [
      "Ltree_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_sf",
      1
     ],
     "destination": [
      "Ltree_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_line",
      0
     ],
     "destination": [
      "Ltree_ml",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_line",
      0
     ],
     "destination": [
      "Ltree_mr",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ltree_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "t_expr",
      0
     ],
     "destination": [
      "Ltree_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_tog",
      0
     ],
     "destination": [
      "Lforest_sel",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_sel",
      0
     ],
     "destination": [
      "Lforest_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_one",
      0
     ],
     "destination": [
      "Lforest_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_ld",
      0
     ],
     "destination": [
      "Lforest_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_lp",
      0
     ],
     "destination": [
      "Lforest_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_tog",
      0
     ],
     "destination": [
      "Lforest_vol",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_vol",
      0
     ],
     "destination": [
      "Lforest_ramp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_ramp",
      0
     ],
     "destination": [
      "Lforest_line",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_sf",
      0
     ],
     "destination": [
      "Lforest_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_sf",
      1
     ],
     "destination": [
      "Lforest_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_line",
      0
     ],
     "destination": [
      "Lforest_ml",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_line",
      0
     ],
     "destination": [
      "Lforest_mr",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lforest_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      1
     ],
     "destination": [
      "Lforest_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_tog",
      0
     ],
     "destination": [
      "Lhouse_sel",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_sel",
      0
     ],
     "destination": [
      "Lhouse_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_one",
      0
     ],
     "destination": [
      "Lhouse_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_ld",
      0
     ],
     "destination": [
      "Lhouse_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_lp",
      0
     ],
     "destination": [
      "Lhouse_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_tog",
      0
     ],
     "destination": [
      "Lhouse_vol",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_vol",
      0
     ],
     "destination": [
      "Lhouse_ramp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_ramp",
      0
     ],
     "destination": [
      "Lhouse_line",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_sf",
      0
     ],
     "destination": [
      "Lhouse_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_sf",
      1
     ],
     "destination": [
      "Lhouse_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_line",
      0
     ],
     "destination": [
      "Lhouse_ml",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_line",
      0
     ],
     "destination": [
      "Lhouse_mr",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      2
     ],
     "destination": [
      "Lhouse_gt",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lhouse_gt",
      0
     ],
     "destination": [
      "Lhouse_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_tog",
      0
     ],
     "destination": [
      "Lbridge_sel",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_sel",
      0
     ],
     "destination": [
      "Lbridge_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_one",
      0
     ],
     "destination": [
      "Lbridge_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_ld",
      0
     ],
     "destination": [
      "Lbridge_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_lp",
      0
     ],
     "destination": [
      "Lbridge_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_tog",
      0
     ],
     "destination": [
      "Lbridge_vol",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_vol",
      0
     ],
     "destination": [
      "Lbridge_ramp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_ramp",
      0
     ],
     "destination": [
      "Lbridge_line",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_sf",
      0
     ],
     "destination": [
      "Lbridge_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_sf",
      1
     ],
     "destination": [
      "Lbridge_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_line",
      0
     ],
     "destination": [
      "Lbridge_ml",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_line",
      0
     ],
     "destination": [
      "Lbridge_mr",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      3
     ],
     "destination": [
      "Lbridge_gt",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lbridge_gt",
      0
     ],
     "destination": [
      "Lbridge_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_tog",
      0
     ],
     "destination": [
      "Lanimal2_sel",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_sel",
      0
     ],
     "destination": [
      "Lanimal2_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_one",
      0
     ],
     "destination": [
      "Lanimal2_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_ld",
      0
     ],
     "destination": [
      "Lanimal2_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_lp",
      0
     ],
     "destination": [
      "Lanimal2_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_tog",
      0
     ],
     "destination": [
      "Lanimal2_vol",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_vol",
      0
     ],
     "destination": [
      "Lanimal2_ramp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_ramp",
      0
     ],
     "destination": [
      "Lanimal2_line",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_sf",
      0
     ],
     "destination": [
      "Lanimal2_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_sf",
      1
     ],
     "destination": [
      "Lanimal2_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_line",
      0
     ],
     "destination": [
      "Lanimal2_ml",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_line",
      0
     ],
     "destination": [
      "Lanimal2_mr",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      4
     ],
     "destination": [
      "Lanimal2_gt",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Lanimal2_gt",
      0
     ],
     "destination": [
      "Lanimal2_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_tog",
      0
     ],
     "destination": [
      "Ewell_metro",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_metro",
      0
     ],
     "destination": [
      "Ewell_rint",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_rint",
      0
     ],
     "destination": [
      "Ewell_radd",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_radd",
      0
     ],
     "destination": [
      "Ewell_metro",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_metro",
      0
     ],
     "destination": [
      "Ewell_play",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_play",
      0
     ],
     "destination": [
      "Ewell_pick",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_pick",
      0
     ],
     "destination": [
      "Ewell_tbi",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_tbi",
      1
     ],
     "destination": [
      "Ewell_spf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_spf",
      0
     ],
     "destination": [
      "Ewell_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_tbi",
      0
     ],
     "destination": [
      "Ewell_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_one",
      0
     ],
     "destination": [
      "Ewell_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_sf",
      0
     ],
     "destination": [
      "Ewell_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_sf",
      1
     ],
     "destination": [
      "Ewell_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      5
     ],
     "destination": [
      "Ewell_gt",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_gt",
      0
     ],
     "destination": [
      "Ewell_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      6
     ],
     "destination": [
      "Ewell_on",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ewell_on",
      0
     ],
     "destination": [
      "Ewell_play",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_tog",
      0
     ],
     "destination": [
      "Educk_metro",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_metro",
      0
     ],
     "destination": [
      "Educk_rint",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_rint",
      0
     ],
     "destination": [
      "Educk_radd",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_radd",
      0
     ],
     "destination": [
      "Educk_metro",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_metro",
      0
     ],
     "destination": [
      "Educk_play",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_play",
      0
     ],
     "destination": [
      "Educk_pick",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_pick",
      0
     ],
     "destination": [
      "Educk_tbi",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_tbi",
      1
     ],
     "destination": [
      "Educk_spf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_spf",
      0
     ],
     "destination": [
      "Educk_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_tbi",
      0
     ],
     "destination": [
      "Educk_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_one",
      0
     ],
     "destination": [
      "Educk_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_sf",
      0
     ],
     "destination": [
      "Educk_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_sf",
      1
     ],
     "destination": [
      "Educk_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      7
     ],
     "destination": [
      "Educk_gt",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_gt",
      0
     ],
     "destination": [
      "Educk_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      8
     ],
     "destination": [
      "Educk_on",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Educk_on",
      0
     ],
     "destination": [
      "Educk_play",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_tog",
      0
     ],
     "destination": [
      "Eanimal_metro",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_metro",
      0
     ],
     "destination": [
      "Eanimal_rint",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_rint",
      0
     ],
     "destination": [
      "Eanimal_radd",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_radd",
      0
     ],
     "destination": [
      "Eanimal_metro",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_metro",
      0
     ],
     "destination": [
      "Eanimal_play",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_play",
      0
     ],
     "destination": [
      "Eanimal_pick",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_pick",
      0
     ],
     "destination": [
      "Eanimal_tbi",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_tbi",
      1
     ],
     "destination": [
      "Eanimal_spf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_spf",
      0
     ],
     "destination": [
      "Eanimal_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_tbi",
      0
     ],
     "destination": [
      "Eanimal_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_one",
      0
     ],
     "destination": [
      "Eanimal_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_sf",
      0
     ],
     "destination": [
      "Eanimal_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_sf",
      1
     ],
     "destination": [
      "Eanimal_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      9
     ],
     "destination": [
      "Eanimal_gt",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_gt",
      0
     ],
     "destination": [
      "Eanimal_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      10
     ],
     "destination": [
      "Eanimal_on",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal_on",
      0
     ],
     "destination": [
      "Eanimal_play",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_tog",
      0
     ],
     "destination": [
      "Eanimal3_metro",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_metro",
      0
     ],
     "destination": [
      "Eanimal3_rint",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_rint",
      0
     ],
     "destination": [
      "Eanimal3_radd",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_radd",
      0
     ],
     "destination": [
      "Eanimal3_metro",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_metro",
      0
     ],
     "destination": [
      "Eanimal3_play",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_play",
      0
     ],
     "destination": [
      "Eanimal3_pick",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_pick",
      0
     ],
     "destination": [
      "Eanimal3_tbi",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_tbi",
      1
     ],
     "destination": [
      "Eanimal3_spf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_spf",
      0
     ],
     "destination": [
      "Eanimal3_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_tbi",
      0
     ],
     "destination": [
      "Eanimal3_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_one",
      0
     ],
     "destination": [
      "Eanimal3_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_sf",
      0
     ],
     "destination": [
      "Eanimal3_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_sf",
      1
     ],
     "destination": [
      "Eanimal3_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      11
     ],
     "destination": [
      "Eanimal3_gt",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_gt",
      0
     ],
     "destination": [
      "Eanimal3_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      12
     ],
     "destination": [
      "Eanimal3_on",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Eanimal3_on",
      0
     ],
     "destination": [
      "Eanimal3_play",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_tog",
      0
     ],
     "destination": [
      "Ething_metro",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_metro",
      0
     ],
     "destination": [
      "Ething_rint",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_rint",
      0
     ],
     "destination": [
      "Ething_radd",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_radd",
      0
     ],
     "destination": [
      "Ething_metro",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_metro",
      0
     ],
     "destination": [
      "Ething_play",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_play",
      0
     ],
     "destination": [
      "Ething_pick",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_pick",
      0
     ],
     "destination": [
      "Ething_tbi",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_tbi",
      1
     ],
     "destination": [
      "Ething_spf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_spf",
      0
     ],
     "destination": [
      "Ething_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_tbi",
      0
     ],
     "destination": [
      "Ething_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_one",
      0
     ],
     "destination": [
      "Ething_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_sf",
      0
     ],
     "destination": [
      "Ething_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_sf",
      1
     ],
     "destination": [
      "Ething_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      13
     ],
     "destination": [
      "Ething_gt",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_gt",
      0
     ],
     "destination": [
      "Ething_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      14
     ],
     "destination": [
      "Ething_on",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ething_on",
      0
     ],
     "destination": [
      "Ething_play",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      5
     ],
     "destination": [
      "Ttogether_water_gt0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_gt0",
      0
     ],
     "destination": [
      "Ttogether_water_pak",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      3
     ],
     "destination": [
      "Ttogether_water_gt1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_gt1",
      0
     ],
     "destination": [
      "Ttogether_water_pak",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_pak",
      0
     ],
     "destination": [
      "Ttogether_water_expr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_tog",
      0
     ],
     "destination": [
      "Ttogether_water_sel",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_sel",
      0
     ],
     "destination": [
      "Ttogether_water_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_one",
      0
     ],
     "destination": [
      "Ttogether_water_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_ld",
      0
     ],
     "destination": [
      "Ttogether_water_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_lp",
      0
     ],
     "destination": [
      "Ttogether_water_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_tog",
      0
     ],
     "destination": [
      "Ttogether_water_vol",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_vol",
      0
     ],
     "destination": [
      "Ttogether_water_ramp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_ramp",
      0
     ],
     "destination": [
      "Ttogether_water_line",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_sf",
      0
     ],
     "destination": [
      "Ttogether_water_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_sf",
      1
     ],
     "destination": [
      "Ttogether_water_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_line",
      0
     ],
     "destination": [
      "Ttogether_water_ml",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_line",
      0
     ],
     "destination": [
      "Ttogether_water_mr",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_water_expr",
      0
     ],
     "destination": [
      "Ttogether_water_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      2
     ],
     "destination": [
      "Ttogether_home_gt0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_gt0",
      0
     ],
     "destination": [
      "Ttogether_home_pak",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      15
     ],
     "destination": [
      "Ttogether_home_gt1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_gt1",
      0
     ],
     "destination": [
      "Ttogether_home_pak",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_pak",
      0
     ],
     "destination": [
      "Ttogether_home_expr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_tog",
      0
     ],
     "destination": [
      "Ttogether_home_sel",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_sel",
      0
     ],
     "destination": [
      "Ttogether_home_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_one",
      0
     ],
     "destination": [
      "Ttogether_home_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_ld",
      0
     ],
     "destination": [
      "Ttogether_home_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_lp",
      0
     ],
     "destination": [
      "Ttogether_home_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_tog",
      0
     ],
     "destination": [
      "Ttogether_home_vol",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_vol",
      0
     ],
     "destination": [
      "Ttogether_home_ramp",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_ramp",
      0
     ],
     "destination": [
      "Ttogether_home_line",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_sf",
      0
     ],
     "destination": [
      "Ttogether_home_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_sf",
      1
     ],
     "destination": [
      "Ttogether_home_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_line",
      0
     ],
     "destination": [
      "Ttogether_home_ml",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_line",
      0
     ],
     "destination": [
      "Ttogether_home_mr",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_home_expr",
      0
     ],
     "destination": [
      "Ttogether_home_tog",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      9
     ],
     "destination": [
      "Ttogether_animals_gt0",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_gt0",
      0
     ],
     "destination": [
      "Ttogether_animals_pak",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      4
     ],
     "destination": [
      "Ttogether_animals_gt1",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_gt1",
      0
     ],
     "destination": [
      "Ttogether_animals_pak",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      11
     ],
     "destination": [
      "Ttogether_animals_gt2",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_gt2",
      0
     ],
     "destination": [
      "Ttogether_animals_pak",
      2
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "route",
      7
     ],
     "destination": [
      "Ttogether_animals_gt3",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_gt3",
      0
     ],
     "destination": [
      "Ttogether_animals_pak",
      3
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_pak",
      0
     ],
     "destination": [
      "Ttogether_animals_expr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_tog",
      0
     ],
     "destination": [
      "Ttogether_animals_metro",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_metro",
      0
     ],
     "destination": [
      "Ttogether_animals_rint",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_rint",
      0
     ],
     "destination": [
      "Ttogether_animals_radd",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_radd",
      0
     ],
     "destination": [
      "Ttogether_animals_metro",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_metro",
      0
     ],
     "destination": [
      "Ttogether_animals_play",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_play",
      0
     ],
     "destination": [
      "Ttogether_animals_pick",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_pick",
      0
     ],
     "destination": [
      "Ttogether_animals_tbi",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_tbi",
      1
     ],
     "destination": [
      "Ttogether_animals_spf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_spf",
      0
     ],
     "destination": [
      "Ttogether_animals_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_tbi",
      0
     ],
     "destination": [
      "Ttogether_animals_one",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_one",
      0
     ],
     "destination": [
      "Ttogether_animals_sf",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_sf",
      0
     ],
     "destination": [
      "Ttogether_animals_ml",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_sf",
      1
     ],
     "destination": [
      "Ttogether_animals_mr",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_ml",
      0
     ],
     "destination": [
      "dac",
      0
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_mr",
      0
     ],
     "destination": [
      "dac",
      1
     ]
    }
   },
   {
    "patchline": {
     "source": [
      "Ttogether_animals_expr",
      0
     ],
     "destination": [
      "Ttogether_animals_tog",
      0
     ]
    }
   }
  ]
 }
}