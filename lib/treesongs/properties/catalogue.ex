defmodule Treesongs.Properties.Catalogue do
  @moduledoc """
  The 57 plots transcribed from the selling catalogue's price schedule.

  Initial statuses come from the colour-coded master plan of 30 November 2026.

  Boundaries were traced from the catalogue master plan and are expressed in the
  coordinate space of `TreesongsWeb.EstateMap`. They are illustrative, not survey data.
  """

  # {plot_number, size_sqm, acres, collection, price_kes, features, boundary}
  @plots [
    {1, 2_023, "0.50", :bungalow, nil, ~w(quiet_inner_road)a,
     "430,1159 480,1208 377,1271 347,1211"},
    {2, 2_023, "0.50", :bungalow, nil, ~w(quiet_inner_road)a,
     "347,1211 377,1271 285,1328 253,1267"},
    {3, 2_023, "0.50", :bungalow, nil, ~w(quiet_inner_road)a,
     "253,1267 285,1328 195,1382 165,1323"},
    {4, 2_023, "0.50", :bungalow, nil, ~w(tea_farms)a,
     "165,1323 195,1382 95,1443 87,1440 87,1368"},
    {5, 2_023, "0.50", :bungalow, nil, ~w(tea_farms)a,
     "99,1263 163,1215 199,1277 190,1286 89,1353"},
    {6, 2_023, "0.50", :bungalow, nil, ~w(tea_farms)a, "163,1215 240,1157 282,1226 199,1277"},
    {7, 2_023, "0.50", :bungalow, nil, ~w(tea_farms)a, "240,1157 310,1104 356,1182 282,1226"},
    {8, 2_023, "0.50", :bungalow, nil, ~w(water_feature)a,
     "310,1104 344,1079 378,1074 430,1137 356,1182"},
    {9, 3_114, "0.77", :bungalow, nil, ~w(water_feature)a,
     "378,1074 478,1102 613,1130 505,1194 482,1186 430,1137"},
    {10, 2_023, "0.50", :select, 17_500_000, ~w(green_corridor)a,
     "695,490 775,520 780,530 757,588 748,595 666,562"},
    {11, 2_023, "0.50", :select, 19_000_000, ~w(green_corridor)a,
     "606,457 695,490 666,562 577,530"},
    {12, 2_023, "0.50", :select, 20_000_000, ~w(tea_farms green_corridor)a,
     "520,427 525,427 606,457 577,530 492,512 489,505"},
    {13, 2_030, "0.50", :signature, 30_000_000, ~w(privacy tea_farms)a,
     "482,524 489,524 552,547 520,641 448,615"},
    {14, 2_030, "0.50", :premier, 22_000_000, ~w(quiet_inner_road)a,
     "552,547 622,571 589,667 520,641"},
    {15, 2_030, "0.50", :select, 20_000_000, ~w(quiet_inner_road)a,
     "622,571 685,596 691,604 656,692 589,667"},
    {16, 2_030, "0.50", :select, 20_000_000, ~w(quiet_inner_road)a,
     "587,667 656,692 626,779 617,784 555,760"},
    {17, 2_030, "0.50", :premier, 22_000_000, ~w(quiet_inner_road)a,
     "516,640 587,667 555,760 484,735"},
    {18, 2_030, "0.50", :signature, 30_000_000, ~w(privacy tea_farms)a,
     "448,615 516,640 484,735 418,711 414,704"},
    {19, 4_050, "1.00", :estate_acre, 70_000_000, ~w(privacy tea_farms water_feature)a,
     "404,724 411,724 465,746 516,774 467,914 398,865 388,855"},
    {20, 4_050, "1.00", :estate_acre, 70_000_000, ~w(privacy water_feature green_corridor)a,
     "516,774 597,803 600,811 541,971 467,914"},
    {21, 4_075, "1.01", :estate_acre, 70_000_000,
     ~w(city_view privacy water_feature green_corridor)a,
     "613,862 621,862 703,900 652,1046 602,1023 573,978 572,970"},
    {22, 4_075, "1.01", :estate_acre, 70_000_000, ~w(city_view privacy water_feature)a,
     "703,900 803,931 808,939 737,1042 690,1069 652,1046"},
    {23, 2_050, "0.51", :signature, 35_000_000, ~w(city_view privacy)a,
     "839,773 908,798 834,905 826,910 793,895"},
    {24, 2_050, "0.51", :premier, 25_000_000, ~w(quiet_inner_road)a,
     "783,753 839,773 793,895 738,877"},
    {25, 2_050, "0.51", :premier, 25_000_000, ~w(quiet_inner_road)a,
     "729,735 783,753 738,877 687,857"},
    {26, 2_050, "0.51", :select, 20_000_000, ~w(quiet_inner_road)a,
     "677,716 729,735 687,857 636,838 631,830"},
    {27, 2_050, "0.51", :signature, 35_000_000, ~w(city_view privacy)a,
     "903,678 940,677 976,691 980,700 908,798 866,783"},
    {28, 2_050, "0.51", :premier, 25_000_000, ~w(quiet_inner_road)a,
     "843,655 903,678 866,783 806,762"},
    {29, 2_050, "0.51", :premier, 25_000_000, ~w(quiet_inner_road)a,
     "776,631 843,655 806,762 740,739"},
    {30, 2_050, "0.51", :select, 20_000_000, ~w(quiet_inner_road)a,
     "712,610 719,610 776,631 740,739 677,716"},
    {31, 2_100, "0.52", :signature, 33_000_000, ~w(city_view green_corridor)a,
     "937,579 1028,612 1030,622 998,678 990,683 911,652"},
    {32, 2_100, "0.52", :select, 20_000_000, ~w(city_view green_corridor)a,
     "842,547 850,547 937,579 911,652 823,621 818,612"},
    {33, 2_055, "0.51", :select, 17_500_000, ~w(green_corridor)a,
     "737,376 815,403 821,410 799,474 789,483 708,447"},
    {34, 2_055, "0.51", :select, 19_000_000, ~w(green_corridor)a,
     "652,344 737,376 708,447 622,416"},
    {35, 2_055, "0.51", :select, 20_000_000, ~w(tea_farms green_corridor)a,
     "585,309 593,309 640,328 652,344 622,416 551,389 547,375"},
    {36, 2_045, "0.51", :signature, 30_000_000, ~w(privacy tea_farms)a,
     "642,231 724,262 693,331 602,298 598,292"},
    {37, 2_045, "0.51", :premier, 22_000_000, ~w(quiet_inner_road)a,
     "724,262 812,293 784,364 693,331"},
    {38, 2_045, "0.51", :select, 20_000_000, ~w(quiet_inner_road)a,
     "812,293 897,326 875,392 869,397 784,364"},
    {39, 2_050, "0.51", :select, 20_000_000, ~w(quiet_inner_road)a,
     "839,216 919,244 924,253 897,326 812,293"},
    {40, 2_050, "0.51", :premier, 22_000_000, ~w(quiet_inner_road)a,
     "753,184 839,216 812,293 724,262"},
    {41, 2_050, "0.51", :signature, 30_000_000, ~w(privacy tea_farms)a,
     "690,150 697,151 738,168 753,184 724,262 642,231"},
    {42, 2_150, "0.53", :signature, 33_000_000, ~w(privacy tea_farms)a,
     "735,64 818,74 786,167 706,140 701,132"},
    {43, 2_150, "0.53", :signature, 33_000_000, ~w(privacy)a,
     "818,74 840,77 896,91 857,193 786,167"},
    {44, 2_150, "0.53", :signature, 33_000_000, ~w(privacy green_corridor)a,
     "896,91 930,101 965,99 926,211 921,217 857,193"},
    {45, 2_023, "0.50", :select, 17_500_000, ~w(green_corridor)a,
     "889,420 895,421 962,446 930,532 868,508 864,500"},
    {46, 2_023, "0.50", :select, 20_000_000, ~w(green_corridor)a,
     "962,446 1034,472 1003,558 930,532"},
    {47, 2_023, "0.50", :signature, 31_000_000, ~w(city_view green_corridor)a,
     "1034,472 1114,501 1117,508 1068,579 1060,583 1003,558"},
    {48, 2_030, "0.50", :signature, 35_000_000, ~w(city_view privacy)a,
     "1097,378 1186,412 1134,487 1126,491 1082,475 1066,452"},
    {49, 2_030, "0.50", :premier, 23_000_000, ~w(quiet_inner_road)a,
     "1015,347 1097,378 1066,452 984,424"},
    {50, 2_030, "0.50", :select, 20_000_000, ~w(quiet_inner_road)a,
     "929,315 1015,347 984,424 905,398 900,391"},
    {51, 2_050, "0.51", :select, 20_000_000, ~w(quiet_inner_road)a,
     "962,223 968,223 1031,247 999,342 929,315"},
    {52, 2_050, "0.51", :premier, 23_000_000, ~w(quiet_inner_road)a,
     "1031,247 1102,273 1067,367 999,342"},
    {53, 2_050, "0.51", :premier, 23_000_000, ~w(quiet_inner_road)a,
     "1102,273 1171,300 1137,393 1067,367"},
    {54, 2_050, "0.51", :signature, 35_000_000, ~w(city_view privacy)a,
     "1171,300 1185,290 1248,314 1251,322 1186,412 1137,393"},
    {55, 4_050, "1.00", :estate_acre, 66_000_000, ~w(city_view privacy water_feature)a,
     "1212,119 1247,163 1281,194 1304,250 1266,304 1258,304 1157,267"},
    {56, 4_050, "1.00", :estate_acre, 66_000_000, ~w(city_view privacy)a,
     "1124,82 1160,90 1205,108 1212,119 1157,267 1071,236"},
    {57, 4_050, "1.00", :estate_acre, 66_000_000, ~w(privacy green_corridor)a,
     "1007,97 1043,93 1074,76 1124,82 1071,236 975,202 973,195"}
  ]

  # Plots not listed here are available.
  @statuses %{
    reserved: [13, 14, 21, 25, 48],
    development: [1, 2, 3, 4, 5, 6, 7, 8, 10],
    booked: [37],
    sold: [43]
  }

  @doc "Returns attributes for every catalogue plot."
  def plots do
    for {number, size, acres, collection, price, features, points} <- @plots do
      %{
        plot_number: number,
        size_sqm: size,
        acres: Decimal.new(acres),
        collection: collection,
        status: initial_status(number),
        price_kes: price,
        features: features,
        map_shape: %{"points" => points}
      }
    end
  end

  for {status, numbers} <- @statuses do
    defp initial_status(number) when number in unquote(numbers), do: unquote(status)
  end

  defp initial_status(_number), do: :available
end
