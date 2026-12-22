"""Independent cent calculator. Citations are packet basenames and LF line numbers."""
from fractions import Fraction as F
from math import ceil

# SPEC.md:3,5,6 "whole cents", "half a cent up", "0 to 1,000,000,000,000 cents"
ZERO = 0
ONE = 1
HALF = F(1, 2)
DOLLAR = 100
# SPEC.md:34 "2.7% is 2700" per "100,000" (one percent = one hundredth).
PERCENT = 100
RATE_SCALE = 100_000
# SPEC.md:31-33 "fraction 0..1,000,000", "millionths, nearest"
MILLION = 1_000_000
# SPEC.md:10-11 "status 0 single ... 1 married filing jointly, 2 head of household"
SINGLE, JOINT, HEAD = 0, 1, 2
# SPEC.md:26 "3 married filing separately"
SEPARATE = 3
# SPEC.md:11,36 "step2 0 or 1", "singleFamilyOnly 0 or 1"
NO, YES = 0, 1
# SPEC.md:39 "0 elsewhere in the county, 1 Miami Beach, 2 Bal Harbour or Surfside"
OTHER, BEACH, EXCLUDED = 0, 1, 2
# INDEX.md:5 "Behind the 2026 version", dr15dss_27.txt:3 "Calendar Year 2027"
Y26, Y27 = 2026, 2027


def _round(value):
    """Round nonnegative cents or millionths, keeping exact half units."""
    return int(value + HALF)


# p15t-2026.txt:621-622 and p15t-2027.txt:612-613 "checked, enter -0-",
# "enter $12,900 if the taxpayer" / "is married filing jointly or $8,600 otherwise"
JOINT_OFFSET = 12_900 * DOLLAR
OTHER_OFFSET = 8_600 * DOLLAR


def _offset(status, checked):
    if checked:
        return ZERO
    return JOINT_OFFSET if status == JOINT else OTHER_OFFSET


# p15t-2026.txt:759-760 and p15t-2027.txt:750-751 "At least", "withhold is:",
# "percentage". Each row stores A in dollars, C in cents, D in percent.
# The first schedule is standard and the second is the checkbox schedule.
WITHHOLDING = {
    (Y26, JOINT, NO): (
        # p15t-2026.txt:762 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2026.txt:763 "$19,300" "$0.00" "10%"
        (19_300, 0, 10),
        # p15t-2026.txt:764 "$44,100" "$2,480.00" "12%"
        (44_100, 248_000, 12),
        # p15t-2026.txt:765 "$120,100" "$11,600.00" "22%"
        (120_100, 1_160_000, 22),
        # p15t-2026.txt:766 "$230,700" "$35,932.00" "24%"
        (230_700, 3_593_200, 24),
        # p15t-2026.txt:767 "$422,850" "$82,048.00" "32%"
        (422_850, 8_204_800, 32),
        # p15t-2026.txt:768 "$531,750" "$116,896.00" "35%"
        (531_750, 11_689_600, 35),
        # p15t-2026.txt:769 "$788,000" "$206,583.50" "37%"
        (788_000, 20_658_350, 37),
    ),
    (Y26, JOINT, YES): (
        # p15t-2026.txt:762 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2026.txt:763 "$16,100" "$0.00" "10%"
        (16_100, 0, 10),
        # p15t-2026.txt:764 "$28,500" "$1,240.00" "12%"
        (28_500, 124_000, 12),
        # p15t-2026.txt:765 "$66,500" "$5,800.00" "22%"
        (66_500, 580_000, 22),
        # p15t-2026.txt:766 "$121,800" "$17,966.00" "24%"
        (121_800, 1_796_600, 24),
        # p15t-2026.txt:767 "$217,875" "$41,024.00" "32%"
        (217_875, 4_102_400, 32),
        # p15t-2026.txt:768 "$272,325" "$58,448.00" "35%"
        (272_325, 5_844_800, 35),
        # p15t-2026.txt:769 "$400,450" "$103,291.75" "37%"
        (400_450, 10_329_175, 37),
    ),
    (Y26, SINGLE, NO): (
        # p15t-2026.txt:772 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2026.txt:773 "$7,500" "$0.00" "10%"
        (7_500, 0, 10),
        # p15t-2026.txt:774 "$19,900" "$1,240.00" "12%"
        (19_900, 124_000, 12),
        # p15t-2026.txt:775 "$57,900" "$5,800.00" "22%"
        (57_900, 580_000, 22),
        # p15t-2026.txt:776 "$113,200" "$17,966.00" "24%"
        (113_200, 1_796_600, 24),
        # p15t-2026.txt:777 "$209,275" "$41,024.00" "32%"
        (209_275, 4_102_400, 32),
        # p15t-2026.txt:778 "$263,725" "$58,448.00" "35%"
        (263_725, 5_844_800, 35),
        # p15t-2026.txt:779 "$648,100" "$192,979.25" "37%"
        (648_100, 19_297_925, 37),
    ),
    (Y26, SINGLE, YES): (
        # p15t-2026.txt:772 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2026.txt:773 "$8,050" "$0.00" "10%"
        (8_050, 0, 10),
        # p15t-2026.txt:774 "$14,250" "$620.00" "12%"
        (14_250, 62_000, 12),
        # p15t-2026.txt:775 "$33,250" "$2,900.00" "22%"
        (33_250, 290_000, 22),
        # p15t-2026.txt:776 "$60,900" "$8,983.00" "24%"
        (60_900, 898_300, 24),
        # p15t-2026.txt:777 "$108,938" "$20,512.00" "32%"
        (108_938, 2_051_200, 32),
        # p15t-2026.txt:778 "$136,163" "$29,224.00" "35%"
        (136_163, 2_922_400, 35),
        # p15t-2026.txt:779 "$328,350" "$96,489.63" "37%"
        (328_350, 9_648_963, 37),
    ),
    (Y26, HEAD, NO): (
        # p15t-2026.txt:782 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2026.txt:783 "$15,550" "$0.00" "10%"
        (15_550, 0, 10),
        # p15t-2026.txt:784 "$33,250" "$1,770.00" "12%"
        (33_250, 177_000, 12),
        # p15t-2026.txt:785 "$83,000" "$7,740.00" "22%"
        (83_000, 774_000, 22),
        # p15t-2026.txt:786 "$121,250" "$16,155.00" "24%"
        (121_250, 1_615_500, 24),
        # p15t-2026.txt:787 "$217,300" "$39,207.00" "32%"
        (217_300, 3_920_700, 32),
        # p15t-2026.txt:788 "$271,750" "$56,631.00" "35%"
        (271_750, 5_663_100, 35),
        # p15t-2026.txt:789 "$656,150" "$191,171.00" "37%"
        (656_150, 19_117_100, 37),
    ),
    (Y26, HEAD, YES): (
        # p15t-2026.txt:782 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2026.txt:783 "$12,075" "$0.00" "10%"
        (12_075, 0, 10),
        # p15t-2026.txt:784 "$20,925" "$885.00" "12%"
        (20_925, 88_500, 12),
        # p15t-2026.txt:785 "$45,800" "$3,870.00" "22%"
        (45_800, 387_000, 22),
        # p15t-2026.txt:786 "$64,925" "$8,077.50" "24%"
        (64_925, 807_750, 24),
        # p15t-2026.txt:787 "$112,950" "$19,603.50" "32%"
        (112_950, 1_960_350, 32),
        # p15t-2026.txt:788 "$140,175" "$28,315.50" "35%"
        (140_175, 2_831_550, 35),
        # p15t-2026.txt:789 "$332,375" "$95,585.50" "37%"
        (332_375, 9_558_550, 37),
    ),
    (Y27, JOINT, NO): (
        # p15t-2027.txt:753 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2027.txt:754 "$20,300" "$0.00" "10%"
        (20_300, 0, 10),
        # p15t-2027.txt:755 "$45,900" "$2,560.00" "12%"
        (45_900, 256_000, 12),
        # p15t-2027.txt:756 "$124,350" "$11,974.00" "22%"
        (124_350, 1_197_400, 22),
        # p15t-2027.txt:757 "$238,550" "$37,098.00" "24%"
        (238_550, 3_709_800, 24),
        # p15t-2027.txt:758 "$436,950" "$84,714.00" "32%"
        (436_950, 8_471_400, 32),
        # p15t-2027.txt:759 "$549,400" "$120,698.00" "35%"
        (549_400, 12_069_800, 35),
        # p15t-2027.txt:760 "$813,950" "$213,290.50" "37%"
        (813_950, 21_329_050, 37),
    ),
    (Y27, JOINT, YES): (
        # p15t-2027.txt:753 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2027.txt:754 "$16,600" "$0.00" "10%"
        (16_600, 0, 10),
        # p15t-2027.txt:755 "$29,400" "$1,280.00" "12%"
        (29_400, 128_000, 12),
        # p15t-2027.txt:756 "$68,625" "$5,987.00" "22%"
        (68_625, 598_700, 22),
        # p15t-2027.txt:757 "$125,725" "$18,549.00" "24%"
        (125_725, 1_854_900, 24),
        # p15t-2027.txt:758 "$224,925" "$42,357.00" "32%"
        (224_925, 4_235_700, 32),
        # p15t-2027.txt:759 "$281,150" "$60,349.00" "35%"
        (281_150, 6_034_900, 35),
        # p15t-2027.txt:760 "$413,425" "$106,645.25" "37%"
        (413_425, 10_664_525, 37),
    ),
    (Y27, SINGLE, NO): (
        # p15t-2027.txt:763 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2027.txt:764 "$8,000" "$0.00" "10%"
        (8_000, 0, 10),
        # p15t-2027.txt:765 "$20,800" "$1,280.00" "12%"
        (20_800, 128_000, 12),
        # p15t-2027.txt:766 "$60,025" "$5,987.00" "22%"
        (60_025, 598_700, 22),
        # p15t-2027.txt:767 "$117,125" "$18,549.00" "24%"
        (117_125, 1_854_900, 24),
        # p15t-2027.txt:768 "$216,325" "$42,357.00" "32%"
        (216_325, 4_235_700, 32),
        # p15t-2027.txt:769 "$272,550" "$60,349.00" "35%"
        (272_550, 6_034_900, 35),
        # p15t-2027.txt:770 "$669,375" "$199,237.75" "37%"
        (669_375, 19_923_775, 37),
    ),
    (Y27, SINGLE, YES): (
        # p15t-2027.txt:763 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2027.txt:764 "$8,300" "$0.00" "10%"
        (8_300, 0, 10),
        # p15t-2027.txt:765 "$14,700" "$640.00" "12%"
        (14_700, 64_000, 12),
        # p15t-2027.txt:766 "$34,313" "$2,993.50" "22%"
        (34_313, 299_350, 22),
        # p15t-2027.txt:767 "$62,863" "$9,274.50" "24%"
        (62_863, 927_450, 24),
        # p15t-2027.txt:768 "$112,463" "$21,178.50" "32%"
        (112_463, 2_117_850, 32),
        # p15t-2027.txt:769 "$140,575" "$30,174.50" "35%"
        (140_575, 3_017_450, 35),
        # p15t-2027.txt:770 "$338,988" "$99,618.88" "37%"
        (338_988, 9_961_888, 37),
    ),
    (Y27, HEAD, NO): (
        # p15t-2027.txt:773 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2027.txt:774 "$16,325" "$0.00" "10%"
        (16_325, 0, 10),
        # p15t-2027.txt:775 "$34,575" "$1,825.00" "12%"
        (34_575, 182_500, 12),
        # p15t-2027.txt:776 "$85,975" "$7,993.00" "22%"
        (85_975, 799_300, 22),
        # p15t-2027.txt:777 "$125,425" "$16,672.00" "24%"
        (125_425, 1_667_200, 24),
        # p15t-2027.txt:778 "$224,625" "$40,480.00" "32%"
        (224_625, 4_048_000, 32),
        # p15t-2027.txt:779 "$280,875" "$58,480.00" "35%"
        (280_875, 5_848_000, 35),
        # p15t-2027.txt:780 "$677,675" "$197,360.00" "37%"
        (677_675, 19_736_000, 37),
    ),
    (Y27, HEAD, YES): (
        # p15t-2027.txt:773 "$0" "$0.00" "0%"
        (0, 0, 0),
        # p15t-2027.txt:774 "$12,463" "$0.00" "10%"
        (12_463, 0, 10),
        # p15t-2027.txt:775 "$21,588" "$912.50" "12%"
        (21_588, 91_250, 12),
        # p15t-2027.txt:776 "$47,288" "$3,996.50" "22%"
        (47_288, 399_650, 22),
        # p15t-2027.txt:777 "$67,013" "$8,336.00" "24%"
        (67_013, 833_600, 24),
        # p15t-2027.txt:778 "$116,613" "$20,240.00" "32%"
        (116_613, 2_024_000, 32),
        # p15t-2027.txt:779 "$144,738" "$29,240.00" "35%"
        (144_738, 2_924_000, 35),
        # p15t-2027.txt:780 "$343,138" "$98,680.00" "37%"
        (343_138, 9_868_000, 37),
    ),
}

# Individual schedules in the same units. Lower endpoints are exclusive
# after the initial row. The first rate applies from zero taxable income.
INCOME = {
    (Y26, JOINT): (
        # rp-25-32.txt:424 "10% of the taxable income"
        (0, 0, 10),
        # rp-25-32.txt:425 "Over $24,800" "$2,480 plus 12%"
        (24_800, 248_000, 12),
        # rp-25-32.txt:427 "Over $100,800" "$11,600 plus 22%"
        (100_800, 1_160_000, 22),
        # rp-25-32.txt:429 "Over $211,400" "$35,932 plus 24%"
        (211_400, 3_593_200, 24),
        # rp-25-32.txt:431 "Over $403,550" "$82,048 plus 32%"
        (403_550, 8_204_800, 32),
        # rp-25-32.txt:433 "Over $512,450" "$116,896 plus 35%"
        (512_450, 11_689_600, 35),
        # rp-25-32.txt:435 "Over $768,700" "$206,583.50 plus 37%"
        (768_700, 20_658_350, 37),
    ),
    (Y26, HEAD): (
        # rp-25-32.txt:443 "10% of the taxable income"
        (0, 0, 10),
        # rp-25-32.txt:444 "Over $17,700" "$1,770 plus 12%"
        (17_700, 177_000, 12),
        # rp-25-32.txt:446 "Over $67,450" "$7,740 plus 22%"
        (67_450, 774_000, 22),
        # rp-25-32.txt:451 "Over $105,700" "$16,155 plus 24%"
        (105_700, 1_615_500, 24),
        # rp-25-32.txt:453 "Over $201,750" "$39,207 plus 32%"
        (201_750, 3_920_700, 32),
        # rp-25-32.txt:455 "Over $256,200" "$56,631 plus 35%"
        (256_200, 5_663_100, 35),
        # rp-25-32.txt:457 "Over $640,600" "$191,171 plus 37%"
        (640_600, 19_117_100, 37),
    ),
    (Y26, SINGLE): (
        # rp-25-32.txt:466 "10% of the taxable income"
        (0, 0, 10),
        # rp-25-32.txt:467 "Over $12,400" "$1,240 plus 12%"
        (12_400, 124_000, 12),
        # rp-25-32.txt:469 "Over $50,400" "$5,800 plus 22%"
        (50_400, 580_000, 22),
        # rp-25-32.txt:471 "Over $105,700" "$17,966 plus 24%"
        (105_700, 1_796_600, 24),
        # rp-25-32.txt:473 "Over $201,775" "$41,024 plus 32%"
        (201_775, 4_102_400, 32),
        # rp-25-32.txt:475 "Over $256,225" "$58,448 plus 35%"
        (256_225, 5_844_800, 35),
        # rp-25-32.txt:477 "Over $640,600" "$192,979.25 plus 37%"
        (640_600, 19_297_925, 37),
    ),
    (Y26, SEPARATE): (
        # rp-25-32.txt:485 "10% of the taxable income"
        (0, 0, 10),
        # rp-25-32.txt:486 "Over $12,400" "$1,240 plus 12%"
        (12_400, 124_000, 12),
        # rp-25-32.txt:488 "Over $50,400" "$5,800 plus 22%"
        (50_400, 580_000, 22),
        # rp-25-32.txt:493 "Over $105,700" "$17,966 plus 24%"
        (105_700, 1_796_600, 24),
        # rp-25-32.txt:495 "Over $201,775" "$41,024 plus 32%"
        (201_775, 4_102_400, 32),
        # rp-25-32.txt:497 "Over $256,225" "$58,448 plus 35%"
        (256_225, 5_844_800, 35),
        # rp-25-32.txt:499 "Over $384,350" "$103,291.75 plus 37%"
        (384_350, 10_329_175, 37),
    ),
    (Y27, JOINT): (
        # irb-2026-48.txt:796 "10% of the taxable income"
        (0, 0, 10),
        # irb-2026-48.txt:797 "Over $25,600" "$2,560.00 plus 12%"
        (25_600, 256_000, 12),
        # irb-2026-48.txt:798 "Over $104,050" "$11,974.00 plus 22%"
        (104_050, 1_197_400, 22),
        # irb-2026-48.txt:799 "Over $218,250" "$37,098.00 plus 24%"
        (218_250, 3_709_800, 24),
        # irb-2026-48.txt:800 "Over $416,650" "$84,714.00 plus 32%"
        (416_650, 8_471_400, 32),
        # irb-2026-48.txt:801 "Over $529,100" "$120,698.00 plus 35%"
        (529_100, 12_069_800, 35),
        # irb-2026-48.txt:802 "Over $793,650" "$213,290.50 plus 37%"
        (793_650, 21_329_050, 37),
    ),
    (Y27, HEAD): (
        # irb-2026-48.txt:805 "10% of the taxable income"
        (0, 0, 10),
        # irb-2026-48.txt:806 "Over $18,250" "$1,825.00 plus 12%"
        (18_250, 182_500, 12),
        # irb-2026-48.txt:807 "Over $69,650" "$7,993.00 plus 22%"
        (69_650, 799_300, 22),
        # irb-2026-48.txt:808 "Over $109,100" "$16,672.00 plus 24%"
        (109_100, 1_667_200, 24),
        # irb-2026-48.txt:809 "Over $208,300" "$40,480.00 plus 32%"
        (208_300, 4_048_000, 32),
        # irb-2026-48.txt:810 "Over $264,550" "$58,480.00 plus 35%"
        (264_550, 5_848_000, 35),
        # irb-2026-48.txt:811 "Over $661,350" "$197,360.00 plus 37%"
        (661_350, 19_736_000, 37),
    ),
    (Y27, SINGLE): (
        # irb-2026-48.txt:814 "10% of the taxable income"
        (0, 0, 10),
        # irb-2026-48.txt:815 "Over $12,800" "$1,280.00 plus 12%"
        (12_800, 128_000, 12),
        # irb-2026-48.txt:816 "Over $52,025" "$5,987.00 plus 22%"
        (52_025, 598_700, 22),
        # irb-2026-48.txt:817 "Over $109,125" "$18,549.00 plus 24%"
        (109_125, 1_854_900, 24),
        # irb-2026-48.txt:818 "Over $208,325" "$42,357.00 plus 32%"
        (208_325, 4_235_700, 32),
        # irb-2026-48.txt:819 "Over $264,550" "$60,349.00 plus 35%"
        (264_550, 6_034_900, 35),
        # irb-2026-48.txt:820 "Over $661,375" "$199,237.75 plus 37%"
        (661_375, 19_923_775, 37),
    ),
    (Y27, SEPARATE): (
        # irb-2026-48.txt:823 "10% of the taxable income"
        (0, 0, 10),
        # irb-2026-48.txt:824 "Over $12,800" "$1,280.00 plus 12%"
        (12_800, 128_000, 12),
        # irb-2026-48.txt:825 "Over $52,025" "$5,987.00 plus 22%"
        (52_025, 598_700, 22),
        # irb-2026-48.txt:826 "Over $109,125" "$18,549.00 plus 24%"
        (109_125, 1_854_900, 24),
        # irb-2026-48.txt:827 "Over $208,325" "$42,357.00 plus 32%"
        (208_325, 4_235_700, 32),
        # irb-2026-48.txt:828 "Over $264,550" "$60,349.00 plus 35%"
        (264_550, 6_034_900, 35),
        # irb-2026-48.txt:829 "Over $396,825" "$106,645.25 plus 37%"
        (396_825, 10_664_525, 37),
    ),
}


# fr-2025-19763-ssa-2026.raw.txt:815 "$184,500 for 2026."
# fr-2026-21796-ssa-2027.raw.txt:838 "$192,300 for 2027."
SS_LIMIT = {Y26: 184_500 * DOLLAR, Y27: 192_300 * DOLLAR}
# s3101.txt:3 "6.2 percent of the wages"
SS = F("6.2") / PERCENT
# s3101.txt:6 "1.45 percent of the wages"
MEDICARE = F("1.45") / PERCENT
# s3101.txt:8 "0.9 percent of wages"
ADDITIONAL = F("0.9") / PERCENT
# s3102.txt:38 "from the employer in excess of $200,000"
ADDITIONAL_START = 200_000 * DOLLAR
# p15-2026.raw.txt:2344,2364 and p15-2027.raw.txt:2431-32,2456
# "exceeds $1 million", "excess is subject to withholding at 37%", "Withhold a flat 22%"
SUPPLEMENTAL_LIMIT = MILLION * DOLLAR
OPTIONAL = F(22, PERCENT)
MANDATORY = F(37, PERCENT)
# s3306.txt:19 "equal to $7,000", ch443.txt:724 "in excess of the first $7,000"
FUTA_LIMIT = 7_000 * DOLLAR
FL_WAGE_LIMIT = 7_000 * DOLLAR
# s3301.txt:2 "6 percent of the total wages", s3302.txt:11 "not exceed 90 percent"
FUTA = F(6, PERCENT) * (ONE - F(90, PERCENT))
# s1401.txt:3,6 "12.4 percent", "2.9 percent"
SE_SS = F("12.4") / PERCENT
SE_MED = F("2.9") / PERCENT
# s1402.txt:30-32 "one-half of the sum of the rates"
NET_FACTOR = ONE - HALF * (SE_SS + SE_MED)
# s1402.txt:52 "net earnings for the taxable year are less than $400"
NET_MIN = 400 * DOLLAR
# s11.txt:5 "21 percent of taxable income"
CORPORATE = F(21, PERCENT)
# rp-25-26.txt:72 "§ 4980H(c)(1) is $3,340"
# irb-2026-22.txt:1171 "§ 4980H(c)(1) is $3,780"
ACA = {Y26: 3_340 * DOLLAR, Y27: 3_780 * DOLLAR}
# SPEC.md:27 "large employer exactly when fullTimeEmployees is 50 or more"
# s4980H.txt:18,21,39 "1⁄12 of $2,000", "at least 50", "reduced by 30"
MONTHS = 12
LARGE = 50
REDUCTION = 30

# ch212.txt:363 "6 percent of the sales price"
STATE_SALES = F(6, PERCENT)
# dr15dss_27.txt:25-26 "Miami-Dade      1%" with both component end dates "None"
COUNTY_SALES = F(1, PERCENT)
# ch212.txt:520 "sales amount above $5,000 ... shall not be subject to the surtax"
SURTAX_LIMIT = 5_000 * DOLLAR
# ch220.txt:248,346 "is 5.5 percent", "exempt from the tax $50,000"
FL_CORPORATE = F("5.5") / PERCENT
EXEMPTION = 50_000 * DOLLAR
# ch220.txt:353 "sales factor representing 50 percent", "property factor representing
# 25 percent", "payroll factor representing 25 percent"
WEIGHTS = (50, 25, 25)
# ch201.txt:125 "35 cents on each $100 or fraction thereof", "may not exceed $2,450"
STAMP_UNIT = 100 * DOLLAR
NOTE_STAMP = 35
NOTE_LIMIT = 2_450 * DOLLAR
# dor-docstamp.txt:43 "60 cents on each $100", "surtax of 45 cents on each $100"
DEED_STAMP = 60
DEED_SURTAX = 45
# budget-fy2026-27-appendix-n.txt:11,47,31 "2% Tourist", "1% Professional",
# "3% Charter Convention". Lines 66-67 "except Miami Beach, Bal Harbour and Surfside",
# "except Bal Harbour and Surfside".
TOURIST = F(2, PERCENT)
SPORTS = F(1, PERCENT)
CONVENTION = F(3, PERCENT)
LODGING = {OTHER: (TOURIST, SPORTS, CONVENTION), BEACH: (CONVENTION,), EXCLUDED: ()}
# 2026-adopted-millage-chart.txt:1,44 "ADOPTED MILLAGE RATES", "3000 ... Uninc. County"
# One mill means one per thousand, with the printed four decimal places preserved.
PER_MILL = 1_000
MILLS = (
    # 2026-adopted-millage-chart.txt:44 "1.9090" "5.4990" "1.0000" "0.1240"
    "1.9090", "5.4990", "1.0000", "0.1240",
    # 2026-adopted-millage-chart.txt:44 "0.0948" "0.0327" "0.1026" "0.0270"
    "0.0948", "0.0327", "0.1026", "0.0270",
    # 2026-adopted-millage-chart.txt:44 "4.5740" "0.3937" "2.3965" "0.2812" "0.4638"
    "4.5740", "0.3937", "2.3965", "0.2812", "0.4638",
)
PROPERTY_RATES = tuple(F(m) / PER_MILL for m in MILLS)


def _schedule(amount, rows, inclusive):
    for start, base, percent in reversed(rows):
        excess = amount - start * DOLLAR
        if excess > ZERO or (inclusive and excess == ZERO):
            return base + F(excess * percent, PERCENT)
    return ZERO


def _withholding(year, wages, periods, status, checked, credits, other, deductions, extra):
    # p15t-2026.txt:613-624,636-657 and p15t-2027.txt:604-615,627-648
    # "If zero or less, enter -0-" on both the annual adjustment and the credit step.
    annual = max(ZERO, wages * periods + other - deductions - _offset(status, checked))
    tax = _schedule(annual, WITHHOLDING[year, status, checked], inclusive=True)
    # Lines 2h and 3b have the same divisor. Credit cannot offset line 4a.
    return _round(F(max(ZERO, tax - credits), periods) + extra)


def _below(amount, prior, ceiling):
    return min(amount, max(ZERO, ceiling - prior))


def _apportion(sales, sales_all, prop, prop_all, payroll, payroll_all):
    # ch220.txt:354-356 "remaining factor shall be 100 percent", "50 percent",
    # "33 1/3 percent" and "66 2/3 percent". Renormalize exactly.
    # SPEC.md:32 "each of the three factors is rounded to millionths, then
    # multiplied by its weight and rounded to millionths again"
    factors = []
    for part, whole, weight in zip((sales, prop, payroll), (sales_all, prop_all, payroll_all), WEIGHTS):
        if whole:
            factors.append((_round(F(part * MILLION, whole)), weight))
    total = sum(weight for _, weight in factors)
    # SPEC.md:47 "when all three totals are zero" has an empty sum by convention.
    return sum(_round(F(factor * weight, total)) for factor, weight in factors)


def _stamp_units(amount):
    return ceil(F(amount, STAMP_UNIT))


def compute(year: int, name: str, args: tuple[int, ...]) -> int:
    """Evaluate a SPEC function for an in-range tuple in the specified year."""
    limit = SS_LIMIT[year]
    if name == "FederalWithholding":
        return _withholding(year, *args)
    if name == "SocialSecurityEmployee":
        wages, ytd = args
        return _round(SS * _below(wages, ytd, limit))
    if name == "MedicareEmployee":
        wages, = args
        return _round(MEDICARE * wages)
    if name == "AdditionalMedicareWithheld":
        wages, ytd = args
        return _round(ADDITIONAL * (wages - _below(wages, ytd, ADDITIONAL_START)))
    if name == "SupplementalWithheld":
        payment, prior = args
        low = _below(payment, prior, SUPPLEMENTAL_LIMIT)
        return _round(OPTIONAL * low + MANDATORY * (payment - low))
    if name == "FUTAEmployer":
        wages, ytd = args
        return _round(FUTA * _below(wages, ytd, FUTA_LIMIT))
    if name == "SelfEmploymentTax":
        profit, ss_wages = args
        net = profit * NET_FACTOR
        if net < NET_MIN:
            return ZERO
        # s1402.txt:51 "in the case of the tax imposed by section 1401(a)"
        return _round(SE_SS * _below(net, ss_wages, limit) + SE_MED * net)
    if name == "CorporateIncomeTax":
        taxable, = args
        return _round(CORPORATE * max(ZERO, taxable))
    if name == "IndividualIncomeTax":
        taxable, status = args
        return _round(_schedule(taxable, INCOME[year, status], inclusive=False))
    if name == "ACAPaymentA":
        count, = args
        if count < LARGE:
            return ZERO
        return _round(F((count - REDUCTION) * ACA[year], MONTHS))
    if name == "FloridaSalesTax":
        price, = args
        return _round(STATE_SALES * price + COUNTY_SALES * min(price, SURTAX_LIMIT))
    if name == "FloridaCorporateTax":
        adjusted, fraction = args
        apportioned = F(adjusted * fraction, MILLION)
        return _round(FL_CORPORATE * max(ZERO, apportioned - EXEMPTION))
    if name == "FloridaApportionment":
        return _apportion(*args)
    if name == "FloridaReemployment":
        wages, ytd, rate = args
        return _round(F(_below(wages, ytd, FL_WAGE_LIMIT) * rate, RATE_SCALE))
    if name == "FloridaNoteStampTax":
        debt, = args
        return min(NOTE_LIMIT, _stamp_units(debt) * NOTE_STAMP)
    if name == "DeedTaxMiamiDade":
        consideration, single = args
        return _stamp_units(consideration) * (DEED_STAMP if single else DEED_STAMP + DEED_SURTAX)
    if name == "MiamiDadeLodgingTaxes":
        rent, place = args
        return sum(_round(rent * rate) for rate in LODGING[place])
    if name == "PropertyTaxUnincorporated":
        value, = args
        return sum(_round(value * rate) for rate in PROPERTY_RATES)
    raise KeyError(name)


def _thresholds(year):
    """Fixed legal breakpoints and selector values. See NOTES for moving boundaries."""
    limit = SS_LIMIT[year]
    wage_edges = set()
    credit_edges = set()
    for (y, status, checked), rows in WITHHOLDING.items():
        if y != year:
            continue
        offset = _offset(status, checked)
        for start, base, _ in rows:
            # Include both printed adjusted wages and the actual gross amount
            # with one annual payment and no other worksheet entries.
            wage_edges.update((start * DOLLAR, start * DOLLAR + offset))
            credit_edges.add(base)
    tax_edges = {a * DOLLAR for (y, _), rows in INCOME.items() if y == year for a, _, _ in rows}
    note_end = NOTE_LIMIT // NOTE_STAMP * STAMP_UNIT
    first_capped = note_end - STAMP_UNIT + ONE
    return {
        "FederalWithholding": {
            "wages": sorted(wage_edges), "periodsPerYear": [ONE],
            "status": [SINGLE, JOINT, HEAD], "step2": [NO, YES],
            "credits": sorted(credit_edges), "otherIncome": sorted(wage_edges),
            "deductions": [ZERO, OTHER_OFFSET, JOINT_OFFSET], "extra": [],
        },
        "SocialSecurityEmployee": {"wages": [limit], "ytd": [limit]},
        "MedicareEmployee": {"wages": []},
        "AdditionalMedicareWithheld": {"wages": [ADDITIONAL_START], "ytd": [ADDITIONAL_START]},
        "SupplementalWithheld": {
            "payment": [SUPPLEMENTAL_LIMIT], "ytdSupplemental": [SUPPLEMENTAL_LIMIT],
        },
        "FUTAEmployer": {"wages": [FUTA_LIMIT], "ytd": [FUTA_LIMIT]},
        "SelfEmploymentTax": {
            "netProfit": [NET_MIN, ceil(NET_MIN / NET_FACTOR), limit, ceil(limit / NET_FACTOR)],
            "ssWages": [limit],
        },
        "CorporateIncomeTax": {"taxableIncome": [ZERO]},
        "IndividualIncomeTax": {
            "taxableIncome": sorted(tax_edges), "status": [SINGLE, JOINT, HEAD, SEPARATE],
        },
        "ACAPaymentA": {"fullTimeEmployees": [REDUCTION, LARGE]},
        "FloridaSalesTax": {"price": [SURTAX_LIMIT]},
        "FloridaCorporateTax": {"adjustedIncome": [ZERO, EXEMPTION], "fractionMillionths": [ZERO, MILLION]},
        "FloridaApportionment": {
            "salesFl": [], "salesAll": [ZERO], "propertyFl": [], "propertyAll": [ZERO],
            "payrollFl": [], "payrollAll": [ZERO],
        },
        "FloridaReemployment": {"wages": [FL_WAGE_LIMIT], "ytd": [FL_WAGE_LIMIT], "rate": []},
        "FloridaNoteStampTax": {"debt": [ZERO, STAMP_UNIT, first_capped - ONE, first_capped, note_end]},
        "DeedTaxMiamiDade": {"consideration": [ZERO, STAMP_UNIT], "singleFamilyOnly": [NO, YES]},
        "MiamiDadeLodgingTaxes": {"rent": [], "place": [OTHER, BEACH, EXCLUDED]},
        "PropertyTaxUnincorporated": {"taxableValue": []},
    }


THRESHOLDS: dict[int, dict[str, dict[str, list[int]]]] = {
    year: _thresholds(year) for year in SS_LIMIT
}
