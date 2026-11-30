#!/usr/bin/env python
import sys
sys.path.insert(0, __file__)

import os
from extrair_bar_v2 import extract_bar

count1 = extract_bar(
    r'E:\Age of Mythology\data\bar.data',
    r'test_output',
    True
)
print('data.bar Count:', count1)