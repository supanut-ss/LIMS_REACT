# LIMS_NK Database - Views, Stored Procedures, Functions, Triggers

> Source: `10.10.60.117` / `LIMS_NK`, extracted 2026-11-25 (read-only). Full definitions are in [LIMS_NK_Module_Definitions.sql](LIMS_NK_Module_Definitions.sql).

## Views (126)

| Name | Modified | Lines | Flags | References |
|---|---|---:|---|---|
| `V_lims_item_analysis_method` | 2022-06-10 12:09:51 | 14 |  | t_lims_analysis_method, t_lims_manage_method_item, t_lims_prefix_limit, t_wms_item, t_wms_item_rm, t_wms_supplier, t_wms_wh, t_wms_wh_item |
| `v_Excel_OutboundStatus` | 2019-11-27 18:29:05 | 8 |  | v_wms_outbound_master |
| `v_inv_reserve_sample_label` | 2026-09-02 22:30:41 | 38 |  | t_inv_location_group, t_inv_reserve_pack, t_inv_reserve_sample |
| `v_lims_bulk_excel_sensory_appearance_summary` | 2022-11-25 11:52:13 | 91 |  | t_lims_bulk_lab_sensory_appearance |
| `v_lims_bulk_excel_sensory_flavor_summary` | 2022-11-25 11:56:51 | 91 |  | t_lims_bulk_lab_sensory_flavor |
| `v_lims_bulk_excel_sensory_odour_summary` | 2022-11-25 11:56:52 | 91 |  | t_lims_bulk_lab_sensory_odour |
| `v_lims_bulk_excel_sensory_summary` | 2022-11-25 11:56:54 | 90 |  | t_lims_bulk_lab_sensory |
| `v_lims_bulk_inbound_qr_code` | 2023-02-03 11:55:03 | 84 |  | t_lims_analysis_method, t_lims_inbound_receive_bulk, t_lims_manage_method_item, t_wms_item, t_wms_item_rm |
| `v_lims_bulk_inbound_qr_code_with_header` | 2022-12-08 11:00:04 | 73 |  | t_lims_inbound_receive_bulk, t_wms_item, t_wms_item_rm |
| `v_lims_bulk_lab_analysis` | 2022-12-01 13:21:30 | 76 | SELECT * | t_lims_bulk_lab_sensory, t_lims_inbound_receive_bulk, t_lims_qaqc_scan_bulk, t_wms_category, t_wms_item, t_wms_item_rm |
| `v_lims_bulk_lab_analysis_chemical` | 2022-11-24 14:58:30 | 63 |  | v_lims_bulk_lab_analysis |
| `v_lims_bulk_lab_analysis_chemical_with_submit` | 2022-11-24 15:08:07 | 71 |  | v_lims_bulk_lab_analysis_with_submit |
| `v_lims_bulk_lab_analysis_with_submit` | 2023-02-01 15:58:07 | 84 | SELECT * | t_lims_analysis_method, t_lims_bulk_lab_sensory, t_lims_inbound_receive_bulk, t_lims_manage_method_item, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_scan_bulk, t_wms_category, t_wms_item, t_wms_item_rm |
| `v_lims_bulk_lab_sensory` | 2022-11-24 15:22:26 | 45 |  | t_lims_bulk_lab_sensory |
| `v_lims_bulk_lab_sensory_appearance` | 2022-11-24 15:27:55 | 46 |  | t_lims_bulk_lab_sensory_appearance |
| `v_lims_bulk_lab_sensory_color_abl` | 2022-11-24 15:28:49 | 31 |  | t_lims_bulk_lab_sensory_color_a, t_lims_bulk_lab_sensory_color_b, t_lims_bulk_lab_sensory_color_l |
| `v_lims_bulk_lab_sensory_flavor` | 2022-11-24 15:30:17 | 46 |  | t_lims_bulk_lab_sensory_flavor |
| `v_lims_bulk_lab_sensory_odour` | 2022-11-24 15:31:42 | 46 |  | t_lims_bulk_lab_sensory_odour |
| `v_lims_bulk_process_control` | 2022-04-21 12:09:59 | 42 |  | t_wms_item_bulk |
| `v_lims_bulk_process_qr_code` | 2022-01-11 13:54:06 | 33 |  | t_lims_bulk_receive, t_wms_item, t_wms_wh_item |
| `v_lims_dashboard_lab_performance_bulk` | 2023-03-07 16:21:09 | 77 |  | t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_scan_bulk |
| `v_lims_dashboard_lab_performance_fg` | 2023-03-07 16:21:24 | 77 |  | t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan_fg |
| `v_lims_dashboard_lab_performance_rm` | 2023-03-07 16:18:30 | 77 |  | t_lims_qaqc_analysis_test, t_lims_qaqc_scan |
| `v_lims_dashboard_table_view` | 2023-03-20 11:41:39 | 105 |  | t_lims_inbound_receive, t_lims_inbound_receive_bulk, t_lims_inbound_receive_fg, t_lims_qaqc_analysis_test, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_process_control_bulk_test, t_lims_qaqc_process_control_fg_test, t_lims_qaqc_scan, t_lims_qaqc_scan_bulk, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item, t_wms_item_rm |
| `v_lims_excel_sensory_appearance_summary` | 2024-10-17 14:16:16 | 103 |  | t_lims_lab_sensory, t_lims_lab_sensory_appearance |
| `v_lims_excel_sensory_flavor_summary` | 2024-10-17 14:16:16 | 103 |  | t_lims_lab_sensory, t_lims_lab_sensory_flavor |
| `v_lims_excel_sensory_odour_summary` | 2024-10-17 14:16:16 | 103 |  | t_lims_lab_sensory, t_lims_lab_sensory_odour |
| `v_lims_excel_sensory_summary` | 2024-10-17 14:16:16 | 100 |  | t_lims_lab_sensory |
| `v_lims_fg_excel_sensory_appearance_summary` | 2022-12-13 13:41:39 | 88 |  | t_lims_fg_lab_sensory_appearance |
| `v_lims_fg_excel_sensory_cook_do_summary` | 2023-02-01 10:06:59 | 70 |  | t_lims_fg_lab_sensory_cook_do |
| `v_lims_fg_excel_sensory_flavor_summary` | 2022-12-13 13:41:39 | 88 |  | t_lims_fg_lab_sensory_flavor |
| `v_lims_fg_excel_sensory_odour_summary` | 2022-12-13 13:41:39 | 89 |  | t_lims_fg_lab_sensory_odour |
| `v_lims_fg_excel_sensory_quick_meal_summary` | 2025-05-23 17:11:59 | 78 |  | t_lims_fg_lab_sensory_quick_meal |
| `v_lims_fg_excel_sensory_summary` | 2022-12-13 13:41:39 | 88 |  | t_lims_fg_lab_sensory |
| `v_lims_fg_inbound_qr_code` | 2023-03-29 16:41:15 | 67 |  | t_lims_inbound_receive_fg, t_wms_item, t_wms_item_rm |
| `v_lims_fg_inbound_qr_code_add_chemical` | 2025-03-27 14:20:29 | 111 |  | t_lims_inbound_receive_fg, t_wms_item, t_wms_item_rm |
| `v_lims_fg_lab_analysis` | 2022-12-13 13:41:39 | 32 | SELECT * | t_lims_fg_lab_sensory, t_lims_inbound_receive_fg, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item, t_wms_item_rm |
| `v_lims_fg_lab_analysis_chemical` | 2022-12-13 13:41:39 | 25 |  | v_lims_fg_lab_analysis |
| `v_lims_fg_lab_analysis_chemical_with_submit` | 2024-10-17 12:49:56 | 37 |  | v_lims_fg_lab_analysis_with_submit |
| `v_lims_fg_lab_analysis_with_submit` | 2024-10-17 12:49:56 | 60 | SELECT * | t_lims_analysis_method, t_lims_fg_lab_sensory, t_lims_inbound_receive_fg, t_lims_manage_method_item, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item, t_wms_item_rm |
| `v_lims_fg_lab_sensory` | 2022-12-13 13:41:39 | 41 |  | t_lims_fg_lab_sensory |
| `v_lims_fg_lab_sensory_appearance` | 2022-12-13 13:41:39 | 42 |  | t_lims_fg_lab_sensory_appearance |
| `v_lims_fg_lab_sensory_color_abl` | 2022-12-13 13:41:39 | 27 |  | t_lims_fg_lab_sensory_color_a, t_lims_fg_lab_sensory_color_b, t_lims_fg_lab_sensory_color_l |
| `v_lims_fg_lab_sensory_cook_do` | 2023-01-19 17:22:27 | 33 |  | t_lims_fg_lab_sensory_cook_do |
| `v_lims_fg_lab_sensory_flavor` | 2022-12-13 13:41:39 | 42 |  | t_lims_fg_lab_sensory_flavor |
| `v_lims_fg_lab_sensory_odour` | 2022-12-13 13:41:40 | 42 |  | t_lims_fg_lab_sensory_odour |
| `v_lims_fg_lab_sensory_quick_meal` | 2025-05-16 13:55:06 | 39 |  | t_lims_fg_lab_sensory_quick_meal |
| `v_lims_inbound_receive_bulk` | 2024-11-21 15:13:50 | 65 |  | t_lims_inbound_receive_bulk, t_lims_qaqc_scan_bulk, t_wms_category, t_wms_item, t_wms_item_rm, t_wms_wh_user |
| `v_lims_inbound_receive_fg` | 2024-11-22 13:08:24 | 73 |  | t_lims_inbound_receive_fg, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item, t_wms_item_rm, t_wms_wh_user |
| `v_lims_lab_analysis` | 2022-04-25 17:42:55 | 74 | SELECT * | t_lims_inbound_receive, t_lims_lab_sensory, t_lims_qaqc_scan, t_wms_category, t_wms_item, t_wms_item_rm |
| `v_lims_lab_analysis_chemical` | 2022-04-26 17:35:25 | 62 |  | v_lims_lab_analysis |
| `v_lims_lab_analysis_chemical_with_submit` | 2022-05-16 16:11:14 | 70 |  | v_lims_lab_analysis_with_submit |
| `v_lims_lab_analysis_with_submit` | 2023-02-01 15:59:17 | 82 | SELECT * | t_lims_analysis_method, t_lims_inbound_receive, t_lims_lab_sensory, t_lims_manage_method_item, t_lims_qaqc_analysis_test, t_lims_qaqc_scan, t_wms_category, t_wms_item, t_wms_item_rm |
| `v_lims_lab_packing_result_detail` | 2025-05-19 08:44:49 | 85 |  | t_lims_lab_packing_inspection_detail |
| `v_lims_lab_sensory` | 2022-04-26 16:03:22 | 44 |  | t_lims_lab_sensory |
| `v_lims_lab_sensory_appearance` | 2022-06-10 14:29:07 | 45 |  | t_lims_lab_sensory_appearance |
| `v_lims_lab_sensory_color_abl` | 2022-05-17 16:27:34 | 30 |  | t_lims_lab_sensory_color_a, t_lims_lab_sensory_color_b, t_lims_lab_sensory_color_l |
| `v_lims_lab_sensory_flavor` | 2022-06-10 14:28:16 | 45 |  | t_lims_lab_sensory_flavor |
| `v_lims_lab_sensory_odour` | 2022-06-10 14:29:28 | 45 |  | t_lims_lab_sensory_odour |
| `v_lims_pm_checking_list` | 2022-04-21 12:11:15 | 73 |  | t_wms_item_pm |
| `v_lims_process_control_test_bulk_with_submit` | 2026-09-08 13:34:39 | 99 |  | t_lims_inbound_receive_bulk, t_lims_manage_process_control, t_lims_qaqc_process_control_bulk_test, t_wms_category, t_wms_item, t_wms_item_rm, t_wms_wh_user |
| `v_lims_process_control_test_fg_with_submit` | 2024-09-19 11:02:29 | 91 |  | t_lims_inbound_receive_fg, t_lims_manage_process_control, t_lims_qaqc_process_control_fg_test, t_wms_category, t_wms_item, t_wms_item_rm, t_wms_wh_user |
| `v_lims_qaqc_analysis_test` | 2022-08-23 08:31:32 | 54 |  | t_lims_analysis_method, t_lims_manage_method_item, t_lims_prefix_limit, t_lims_qaqc_analysis_test |
| `v_lims_qaqc_analysis_test_bulk` | 2024-07-25 11:31:00 | 56 |  | t_lims_analysis_method, t_lims_manage_method_item, t_lims_prefix_limit, t_lims_qaqc_analysis_test_bulk, t_wms_item_rm |
| `v_lims_qaqc_analysis_test_bulk_supervisor` | 2024-09-09 10:27:52 | 53 |  | t_lims_analysis_method, t_lims_manage_method_item, t_lims_prefix_limit, t_lims_qaqc_analysis_test_bulk |
| `v_lims_qaqc_analysis_test_fg` | 2022-12-13 13:41:40 | 49 |  | t_lims_analysis_method, t_lims_manage_method_item, t_lims_prefix_limit, t_lims_qaqc_analysis_test_fg |
| `v_lims_qaqc_analysis_test_fg_supervisor` | 2024-09-09 10:27:52 | 50 |  | t_lims_analysis_method, t_lims_manage_method_item, t_lims_prefix_limit, t_lims_qaqc_analysis_test_fg |
| `v_lims_qaqc_analysis_test_supervisor` | 2024-09-09 10:27:52 | 66 |  | t_lims_analysis_method, t_lims_manage_method_item, t_lims_prefix_limit, t_lims_qaqc_analysis_test |
| `v_lims_qaqc_scan` | 2026-02-12 08:57:00 | 141 | SELECT * | t_lims_inbound_receive, t_lims_qaqc_analysis_test, t_lims_qaqc_scan, t_wms_category, t_wms_item, t_wms_item_rm, t_wms_supplier, usf_lims_fg_analysis_all_method |
| `v_lims_qaqc_scan_bulk` | 2025-10-22 13:18:32 | 123 | SELECT * | t_lims_inbound_receive_bulk, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_scan_bulk, t_wms_category, t_wms_item, t_wms_item_rm, usf_lims_fg_analysis_all_method |
| `v_lims_qaqc_scan_bulk_item_rm` | 2022-11-18 16:20:19 | 58 |  | t_lims_inbound_receive_bulk, t_wms_item_rm |
| `v_lims_qaqc_scan_bulk_with_submit` | 2023-01-30 12:14:47 | 113 |  | t_lims_analysis_method, t_lims_inbound_receive_bulk, t_lims_manage_method_item, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_scan_bulk, t_wms_category, t_wms_item, t_wms_item_rm |
| `v_lims_qaqc_scan_fg` | 2026-09-03 11:29:52 | 120 | SELECT * | t_lims_inbound_receive_fg, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item, t_wms_item_rm, usf_lims_fg_analysis_all_method |
| `v_lims_qaqc_scan_fg_item_rm` | 2022-12-13 13:41:40 | 57 |  | t_lims_inbound_receive_fg, t_wms_item_rm |
| `v_lims_qaqc_scan_fg_with_submit` | 2023-01-29 21:57:44 | 112 |  | t_lims_analysis_method, t_lims_inbound_receive_fg, t_lims_manage_method_item, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item, t_wms_item_rm |
| `v_lims_qaqc_scan_item_rm` | 2023-01-26 16:39:37 | 71 |  | t_lims_inbound_receive, t_wms_item_rm |
| `v_lims_qaqc_scan_with_submit` | 2025-08-26 09:45:41 | 122 |  | t_lims_analysis_method, t_lims_inbound_receive, t_lims_manage_method_item, t_lims_qaqc_analysis_test, t_lims_qaqc_scan, t_wms_category, t_wms_item, t_wms_item_rm |
| `v_lims_qmr_review` | 2024-12-25 15:47:29 | 124 | SELECT * | t_lims_qaqc_analysis_test, t_lims_qaqc_scan, t_wms_supplier, v_lims_qaqc_scan |
| `v_lims_qmr_review_bulk` | 2024-12-25 15:47:55 | 146 | SELECT * | t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_process_control_bulk_test, v_lims_qaqc_scan_bulk |
| `v_lims_qmr_review_fg` | 2025-09-02 11:58:04 | 131 | SELECT * | t_lims_qaqc_analysis_test_fg, t_lims_qaqc_process_control_fg_test, v_lims_qaqc_scan_fg |
| `v_lims_upload_document` | 2024-11-04 08:42:44 | 10 |  | t_lims_upload_document |
| `v_lims_validation_data` | 2024-07-01 15:22:13 | 37 |  | t_lims_analysis_method, t_lims_manage_method_item, t_lims_prefix_limit, t_wms_category, t_wms_item, t_wms_item_rm, t_wms_wh, t_wms_wh_item |
| `v_lims_validation_header` | 2024-07-01 15:22:13 | 16 |  | t_lims_validation_data |
| `v_nc_document` | 2024-01-24 16:36:41 | 38 |  | t_nc_document, t_nc_document_apporve, t_nc_document_item, t_nc_trouble, usf_nc_find_location_by_document |
| `v_nc_judgement_conclusion` | 2024-01-24 16:37:19 | 14 |  | t_nc_document_item_judgement_building, usf_nc_find_conclusion_approve |
| `v_nc_judgement_nc_verification` | 2024-01-24 16:37:18 | 16 |  | t_nc_document_item_judgement_building, usf_nc_find_nc_verification_approve |
| `v_st_excel_sensory_summary` | 2025-08-06 16:29:15 | 90 |  | t_st_lab_sensory |
| `v_st_lab_analysis` | 2025-06-18 09:33:56 | 24 |  | t_st_qaqc_scan, t_st_special_test_receive |
| `v_st_lab_analysis_with_submit` | 2025-06-18 09:33:56 | 49 |  | t_st_analysis_method, t_st_qaqc_analysis_test, t_st_qaqc_scan, t_st_request_detail, t_st_request_header, t_st_special_test_receive |
| `v_st_lab_sensory` | 2025-05-13 14:52:19 | 41 |  | t_st_lab_sensory |
| `v_st_lab_sensory_color_abl` | 2025-08-06 16:39:14 | 28 |  | t_st_lab_sensory_color_a, t_st_lab_sensory_color_b, t_st_lab_sensory_color_l |
| `v_st_mapping_building_user` | 2025-07-15 09:58:35 | 25 |  | t_st_building, t_st_building_user, v_wms_user |
| `v_st_qaqc_analysis_test` | 2025-05-13 14:52:19 | 47 |  | t_lims_prefix_limit, t_st_analysis_method, t_st_manage_method_item, t_st_qaqc_analysis_test |
| `v_st_qaqc_scan` | 2025-06-18 09:33:56 | 83 | SELECT * | t_st_analysis_method, t_st_qaqc_analysis_test, t_st_qaqc_scan, t_st_request_detail, t_st_request_header, t_st_special_test_receive |
| `v_st_qaqc_supervisor_review` | 2025-06-25 11:37:43 | 84 | SELECT * | t_st_analysis_method, t_st_qaqc_analysis_test, t_st_qaqc_scan, t_st_request_detail, t_st_request_header, t_st_special_test_receive |
| `v_st_special_test_receive_item_method` | 2025-05-13 14:52:19 | 39 |  | t_lims_prefix_limit, t_st_manage_method_item, t_st_qaqc_scan, t_st_request_method, t_st_request_sample_item, t_st_special_test_receive |
| `v_st_special_test_receive_qr` | 2025-07-30 10:23:53 | 34 |  | t_st_request_method, t_st_special_test_receive |
| `v_st_special_test_report_1` | 2025-05-13 14:52:19 | 61 |  | ConvertSuperScript, t_st_analysis_method, t_st_qaqc_analysis_test, t_st_qaqc_scan, t_st_request_detail, t_st_request_detail_objective, t_st_request_header, t_st_special_test_receive |
| `v_sw_mapping_building_item` | 2024-07-02 09:48:12 | 39 |  | t_sw_building, t_sw_building_item, t_sw_item, t_sw_product_group |
| `v_sw_mapping_building_user` | 2024-07-02 09:48:12 | 24 |  | t_sw_building, t_sw_building_user, v_wms_user |
| `v_sw_swab_lab_analysis` | 2024-07-02 09:48:12 | 28 |  | t_sw_item, t_sw_swab_qaqc_scan, t_sw_swab_receive, t_wms_category |
| `v_sw_swab_lab_analysis_with_submit` | 2024-07-02 09:48:12 | 56 |  | t_sw_analysis_method, t_sw_item, t_sw_manage_method_item, t_sw_swab_qaqc_analysis_test, t_sw_swab_qaqc_scan, t_sw_swab_receive, t_wms_category |
| `v_sw_swab_qaqc_analysis_test` | 2024-11-21 09:51:52 | 47 |  | t_lims_prefix_limit, t_sw_analysis_method, t_sw_manage_method_item, t_sw_swab_qaqc_analysis_test |
| `v_sw_swab_qaqc_scan` | 2024-07-02 09:48:12 | 76 | SELECT * | t_sw_item, t_sw_swab_qaqc_analysis_test, t_sw_swab_qaqc_scan, t_sw_swab_receive, t_wms_category |
| `v_sw_swab_qmr_review` | 2024-07-02 09:48:12 | 75 | SELECT * | t_sw_swab_qaqc_analysis_test, v_sw_swab_qaqc_scan |
| `v_sw_swab_qr` | 2024-07-09 15:13:19 | 23 |  | t_sw_item, t_sw_swab_receive |
| `v_sw_waste_water_lab_analysis` | 2024-07-02 09:48:12 | 21 |  | t_sw_item, t_sw_waste_water_qaqc_scan, t_sw_waste_water_receive, t_wms_category |
| `v_sw_waste_water_lab_analysis_with_submit` | 2024-07-02 09:48:12 | 47 |  | t_sw_analysis_method, t_sw_item, t_sw_manage_method_item, t_sw_waste_water_qaqc_analysis_test, t_sw_waste_water_qaqc_scan, t_sw_waste_water_receive, t_wms_category |
| `v_sw_waste_water_qaqc_analysis_test` | 2024-07-02 09:48:13 | 46 |  | t_lims_prefix_limit, t_sw_analysis_method, t_sw_manage_method_item, t_sw_waste_water_qaqc_analysis_test |
| `v_sw_waste_water_qaqc_scan` | 2024-07-02 09:48:12 | 66 | SELECT * | t_sw_item, t_sw_waste_water_qaqc_analysis_test, t_sw_waste_water_qaqc_scan, t_sw_waste_water_receive, t_wms_category |
| `v_sw_waste_water_qmr_review` | 2024-07-02 09:48:12 | 68 | SELECT * | t_sw_waste_water_qaqc_analysis_test, v_sw_waste_water_qaqc_scan |
| `v_sw_waste_water_qr` | 2024-07-02 09:48:13 | 66 |  | t_sw_manage_method_item, t_sw_waste_water_receive |
| `v_web_document` | 2025-03-27 15:35:45 | 9 |  | t_lims_documents |
| `v_web_masterfile` | 2024-12-06 10:33:02 | 9 |  | t_lims_master_file |
| `v_wms_mapping_item_bulk_fg` | 2024-10-17 13:10:12 | 35 |  | t_wms_item, t_wms_item_bulk_fg, t_wms_item_rm |
| `v_wms_mapping_location_category` | 2020-03-05 01:50:36 | 38 |  | t_wms_category, t_wms_location, t_wms_location_category, t_wms_wh |
| `v_wms_mapping_location_customer` | 2020-03-05 01:50:42 | 34 |  | t_wms_customer, t_wms_customer_location, t_wms_location, t_wms_wh |
| `v_wms_mapping_location_item` | 2020-06-15 11:52:38 | 31 |  | t_wms_item, t_wms_location, t_wms_location_item |
| `v_wms_mapping_user_customer` | 2019-11-28 09:40:34 | 25 |  | t_wms_customer, t_wms_customer_user, v_wms_user |
| `v_wms_mapping_user_owner` | 2019-11-28 09:40:34 | 24 |  | t_wms_owner, t_wms_owner_user, v_wms_user |
| `v_wms_mapping_user_warehouse` | 2019-11-28 09:40:34 | 29 |  | t_wms_location, t_wms_pick_area, t_wms_wh, t_wms_wh_user, v_wms_user |
| `v_wms_mapping_warehouse_item` | 2019-11-28 09:37:49 | 30 |  | t_wms_item, t_wms_wh, t_wms_wh_item |
| `v_wms_mapping_warehouse_item_line` | 2022-10-01 11:40:55 | 46 |  | t_com_combobox_item, t_wms_item, t_wms_wh, t_wms_wh_item, t_wms_wh_item_line |
| `v_wms_mapping_warehouse_item_packing_machine` | 2022-10-18 13:27:22 | 40 |  | t_lims_packing_machine, t_wms_item, t_wms_wh, t_wms_wh_item, t_wms_wh_item_packing_machine |
| `v_wms_user` | 2022-04-08 13:11:43 | 12 |  | LIMS_NK_Security..t_com_user, LIMS_NK_Security..t_com_user_application |
| `v_wms_user_group` | 2020-03-20 20:03:34 | 22 |  | WM3_Security..t_com_application, WM3_Security..t_com_user, WM3_Security..t_com_user_application, WM3_Security..t_com_user_group |

## Stored procedures (75)

| Name | Modified | Lines | Flags | References |
|---|---|---:|---|---|
| `GetDateServer` | 2020-07-30 17:33:03 | 19 |  |  |
| `Rebuild_All_index` | 2024-09-25 10:16:58 | 38 | CURSOR, DYNAMIC SQL |  |
| `_usp_string_query_paging` | 2020-07-30 17:33:03 | 57 | DYNAMIC SQL, SELECT * |  |
| `sp_alterdiagram` | 2020-10-28 14:29:55 | 65 |  | sysdiagrams |
| `sp_create_text` | 2020-07-30 17:33:03 | 25 |  |  |
| `sp_creatediagram` | 2020-10-28 14:29:55 | 58 |  | sysdiagrams |
| `sp_dropdiagram` | 2020-10-28 14:29:55 | 41 |  | sysdiagrams |
| `sp_helpdiagramdefinition` | 2020-10-28 14:29:55 | 40 |  | sysdiagrams |
| `sp_helpdiagrams` | 2020-10-28 14:29:55 | 31 |  | sysdiagrams |
| `sp_renamediagram` | 2020-10-28 14:29:55 | 62 |  | sysdiagrams |
| `sp_upgraddiagrams` | 2020-10-28 14:29:55 | 60 |  | dtproperties, sysdiagrams |
| `usp_HostInterfaceManager` | 2021-06-21 17:46:54 | 1507 |  | t_com_process_log, t_host_wms_receipt_conf_detail_export, t_host_wms_receipt_conf_header_export, t_host_wms_ship_conf_detail_export, t_host_wms_ship_conf_header_export, t_host_wms_trans_export, usf_get_locale_text_value |
| `usp_LogManager` | 2021-06-21 17:46:53 | 906 |  | t_com_process_log, t_com_tran_log, t_com_transaction, usf_get_locale_text_value, usp_HostInterfaceManager |
| `usp_bulk_receive_generate_running` | 2021-12-21 10:13:39 | 62 |  | t_wms_rule, t_wms_running_bulk_receive |
| `usp_com_control_ins` | 2020-07-30 17:33:06 | 51 |  | t_com_controls |
| `usp_com_user` | 2020-07-30 17:33:06 | 22 |  | ConSOH_Security..t_com_user |
| `usp_convert_varchar_to_datetime` | 2020-07-30 17:33:06 | 108 |  | t_wms_rule, usf_get_resouce_value |
| `usp_generate_receipt_number` | 2020-07-30 17:33:06 | 59 |  | t_wms_inbound_master, t_wms_receipt_header |
| `usp_get_HostInterfaceID` | 2020-07-30 17:33:06 | 40 |  | t_com_interface_running |
| `usp_get_application_name` | 2020-07-30 17:33:06 | 12 |  | WM3_Security..t_com_application |
| `usp_get_resouce_value` | 2020-07-30 17:33:06 | 67 |  | t_com_resource_detail, t_com_resource_master |
| `usp_get_wh_rule` | 2020-07-30 17:33:06 | 16 |  | t_wms_rule |
| `usp_inbound_generate_running_order` | 2024-12-06 10:55:28 | 63 |  | t_wms_rule, t_wms_running_inbound_order |
| `usp_insert_transaction` | 2021-03-15 19:13:47 | 94 | CURSOR, SELECT * | t_com_transaction, t_wms_wh |
| `usp_interface_process_log` | 2020-07-30 17:33:07 | 41 |  | t_interface_process_log_result, usf_get_locale_text_value |
| `usp_lims_dashboard_abnormal_result` | 2023-03-20 09:55:14 | 115 |  | ConvertToFloat, t_lims_analysis_method, t_lims_inbound_receive, t_lims_manage_method_item, t_lims_qaqc_analysis_test, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan, t_lims_qaqc_scan_bulk, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item |
| `usp_lims_dashboard_lab_performance` | 2023-03-21 18:00:27 | 279 |  | t_lims_inbound_receive, t_lims_inbound_receive_fg, t_lims_qaqc_analysis_test, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan, t_lims_qaqc_scan_bulk, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item, t_wms_item_rm |
| `usp_lims_dashboard_lab_performance_chemical` | 2023-03-21 20:59:57 | 316 |  | t_lims_analysis_method, t_lims_inbound_receive, t_lims_inbound_receive_fg, t_lims_manage_method_item, t_lims_qaqc_analysis_test, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan, t_lims_qaqc_scan_bulk, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item, t_wms_item_rm |
| `usp_lims_dashboard_lab_performance_chemical_fg_monitoring` | 2023-03-21 21:17:21 | 127 |  | t_lims_analysis_method, t_lims_inbound_receive_fg, t_lims_manage_method_item, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan_fg, t_wms_item, t_wms_item_rm |
| `usp_lims_dashboard_lab_performance_fg_monitoring` | 2023-03-21 21:17:17 | 111 |  | t_lims_inbound_receive_fg, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan_fg, t_wms_item, t_wms_item_rm |
| `usp_lims_dashboard_lab_performance_micro` | 2023-03-21 21:00:08 | 316 |  | t_lims_analysis_method, t_lims_inbound_receive, t_lims_inbound_receive_fg, t_lims_manage_method_item, t_lims_qaqc_analysis_test, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan, t_lims_qaqc_scan_bulk, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item, t_wms_item_rm |
| `usp_lims_dashboard_lab_performance_micro_fg_monitoring` | 2023-03-21 21:17:15 | 126 |  | t_lims_analysis_method, t_lims_inbound_receive_fg, t_lims_manage_method_item, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan_fg, t_wms_item, t_wms_item_rm |
| `usp_lims_dashboard_lab_performance_pm` | 2023-03-21 21:04:54 | 119 |  | t_lims_analysis_method, t_lims_inbound_receive, t_lims_manage_method_item, t_lims_qaqc_analysis_test, t_lims_qaqc_scan, t_wms_category, t_wms_item |
| `usp_lims_dashboard_lab_performance_sensory` | 2023-03-21 21:01:23 | 316 |  | t_lims_analysis_method, t_lims_inbound_receive, t_lims_inbound_receive_fg, t_lims_manage_method_item, t_lims_qaqc_analysis_test, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan, t_lims_qaqc_scan_bulk, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item, t_wms_item_rm |
| `usp_lims_dashboard_lab_performance_sensory_fg_monitoring` | 2023-03-21 21:17:14 | 126 |  | t_lims_analysis_method, t_lims_inbound_receive_fg, t_lims_manage_method_item, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan_fg, t_wms_item, t_wms_item_rm |
| `usp_lims_dashboard_lab_result_monitoring` | 2023-03-21 12:24:44 | 113 |  | t_lims_analysis_method, t_lims_inbound_receive, t_lims_inbound_receive_bulk, t_lims_inbound_receive_fg, t_lims_manage_method_item, t_lims_qaqc_analysis_test, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan, t_lims_qaqc_scan_bulk, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item, t_wms_item_rm |
| `usp_lims_dashboard_productivity` | 2023-03-21 21:23:53 | 59 |  | CalProductivity, t_lims_analysis_method, t_lims_inbound_receive, t_lims_manage_method_item, t_lims_qaqc_analysis_test, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan, t_lims_qaqc_scan_bulk, t_lims_qaqc_scan_fg, t_wms_category, t_wms_item |
| `usp_lims_get_coa_list` | 2024-12-02 09:09:55 | 811 | SELECT * | ConvertSuperScript, t_lims_analysis_method, t_lims_coa, t_lims_coa_additional_list, t_lims_coa_mapping_item, t_lims_inbound_receive_bulk, t_lims_inbound_receive_fg, t_lims_manage_coa_additional, t_lims_manage_method_item, t_lims_qaqc_analysis_test_bulk, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan_bulk, t_lims_qaqc_scan_fg, t_lims_qmr_signature, t_wms_item_rm, v_lims_qaqc_scan_bulk, v_lims_qaqc_scan_fg |
| `usp_lims_get_coa_list_cook_do` | 2024-09-25 14:01:09 | 210 |  | ConvertCodeProduction, t_lims_analysis_method, t_lims_coa, t_lims_coa_mapping_item, t_lims_inbound_receive_fg, t_lims_manage_method_item, t_lims_qaqc_analysis_test_fg, t_lims_qaqc_scan_fg, t_lims_qmr_signature, t_wms_item_rm |
| `usp_lims_get_supervisor_submit_status` | 2023-01-27 12:34:35 | 15 |  | t_lims_qaqc_analysis_test |
| `usp_lims_interface_bulk_to_wms_dynamic` | 2023-03-08 09:49:35 | 150 |  | t_lims_interface_fg_to_wms, t_lims_transaction, t_lims_uom, t_wms_item_rm, t_wms_wh, t_wms_wh_item, v_lims_qmr_review_bulk |
| `usp_lims_item_rm_to_wms_item_qa` | 2022-08-22 18:22:55 | 216 | SELECT *, LINKED SERVER | 10.232.50.55.WM3..t_wms_item, 10.232.50.55.WM3..t_wms_item_qa, 10.232.50.55.WM3..t_wms_supplier, LIMS_NK..t_wms_item, LIMS_NK..t_wms_supplier, t_com_interface, t_wms_item_rm |
| `usp_lims_receive_interface` | 2025-10-07 13:27:50 | 156 | LINKED SERVER | 10.232.50.55.WM3..t_host_wms_receipt_conf_detail_export, 10.232.50.55.WM3..t_host_wms_receipt_conf_header_export, t_lims_inbound_receive, t_lims_uom, t_wms_item, t_wms_item_rm, t_wms_supplier, t_wms_wh |
| `usp_lims_to_lims_receive_interface` | 2022-08-09 17:25:50 | 154 |  | t_host_wms_receipt_conf_detail_export, t_host_wms_receipt_conf_header_export, t_lims_inbound_receive, t_lims_uom, t_wms_item, t_wms_item_rm, t_wms_supplier, t_wms_wh |
| `usp_mapping_customer_location` | 2020-07-30 17:33:07 | 54 |  | _usp_string_query_paging |
| `usp_mapping_customer_location_save` | 2020-07-30 17:33:07 | 141 |  | t_wms_customer_location, usf_get_locale_id, usf_get_resouce_value, usp_LogManager |
| `usp_mapping_location_item` | 2021-07-02 10:44:40 | 71 |  | _usp_string_query_paging |
| `usp_mapping_location_item_save` | 2020-07-30 17:33:07 | 140 |  | t_wms_location_item, usf_get_locale_id, usf_get_resouce_value, usp_LogManager |
| `usp_nc_dashboard_financial_part` | 2024-05-17 15:45:53 | 112 | NOLOCK | _usp_string_query_paging |
| `usp_nc_dashboard_operation_part` | 2024-05-17 15:45:51 | 59 | NOLOCK | _usp_string_query_paging |
| `usp_nc_dashboard_specific_trouble` | 2024-05-17 15:45:49 | 99 | NOLOCK | SplitString, _usp_string_query_paging, t_nc_com_combobox_item, t_nc_document, t_nc_document_item, t_nc_trouble |
| `usp_nc_dashboard_trouble_classification` | 2024-05-17 15:45:48 | 53 | NOLOCK | t_nc_document, t_nc_trouble |
| `usp_nc_dashboard_trouble_location` | 2024-05-17 15:45:45 | 53 | NOLOCK | t_nc_document, t_nc_document_item |
| `usp_nc_job_send_mail` | 2024-01-24 16:38:04 | 71 | NOLOCK | msdb..sp_send_dbmail, t_nc_email_sending_repository |
| `usp_nc_nonconforming_report` | 2026-11-02 21:33:19 | 387 |  | t_nc_approval_route_level, t_nc_approval_route_level_condition, t_nc_approval_route_level_detail, t_nc_document, t_nc_document_apporve, t_nc_document_apporve_detail, t_nc_document_item, t_nc_document_item_judgement, t_nc_trouble, t_nc_user_department |
| `usp_nc_nonconforming_report_sub_conclusion_sec` | 2024-01-24 16:38:00 | 31 |  | t_nc_document_item_judgement, t_nc_document_item_judgement_building, t_nc_document_item_judgement_building_approve |
| `usp_nc_nonconforming_report_sub_conclusion_sv` | 2024-01-24 16:37:58 | 31 |  | t_nc_document_item_judgement, t_nc_document_item_judgement_building, t_nc_document_item_judgement_building_approve |
| `usp_nc_nonconforming_report_sub_nc` | 2024-01-30 16:41:26 | 38 |  | t_nc_condition, t_nc_document_item, t_nc_document_item_judgement, t_nc_document_item_judgement_building |
| `usp_nc_nonconforming_report_sub_nc_approve` | 2024-01-24 16:37:52 | 76 |  | t_nc_approval_route_level, t_nc_approval_route_level_detail, t_nc_document_apporve, t_nc_document_apporve_detail, t_nc_document_item_judgement, t_nc_document_item_judgement_building, t_nc_document_item_judgement_building_approve |
| `usp_ocr_callback_remap` | 2026-11-17 13:48:48 | 561 | CURSOR | t_interface_lims_ocr_callback, t_interface_lims_ocr_result, t_interface_lims_ocr_result_item, t_lims_coa_parameter, t_lims_coa_parameter_mapping, t_lims_inbound_receive, t_lims_manage_coa_parameter, t_lims_qaqc_coa_parameter_test, t_lims_qaqc_coa_parameter_transaction, t_lims_qaqc_scan, t_wms_item_rm |
| `usp_processLog_Insert` | 2020-07-30 17:33:10 | 74 |  | t_com_process_log, t_com_resource_detail, t_com_resource_master, t_wms_wh, usp_send_mail_error_interface |
| `usp_resource_ins` | 2020-07-30 17:33:10 | 87 | SELECT * | t_com_resource_detail, t_com_resource_master |
| `usp_resource_ins_group` | 2020-07-30 17:33:10 | 91 | SELECT * | t_com_resource_detail, t_com_resource_master, usp_resource_ins |
| `usp_resource_interface_ins` | 2020-07-30 17:33:10 | 73 |  | t_com_resource_detail, t_com_resource_master |
| `usp_resource_pda_ins` | 2020-07-30 17:33:10 | 73 |  | t_com_resource_detail, t_com_resource_master |
| `usp_st_request_generate_running` | 2025-07-01 09:20:21 | 65 |  | t_st_running_special_test, t_wms_rule |
| `usp_st_special_test_report_1` | 2026-08-11 14:21:24 | 211 |  | ConvertSuperScript, t_lims_staff_signature, t_st_analysis_method, t_st_lab_sensory, t_st_qaqc_analysis_test, t_st_qaqc_scan, t_st_request_detail, t_st_request_detail_objective, t_st_request_header, t_st_special_test_receive |
| `usp_st_special_test_report_2` | 2025-12-24 16:13:20 | 132 |  | t_lims_documents, t_lims_staff_signature, t_st_qaqc_analysis_test, t_st_qaqc_scan, t_st_request_detail, t_st_request_detail_objective, t_st_request_header, t_st_special_test_receive |
| `usp_st_special_test_report_3` | 2026-08-19 10:20:45 | 213 |  | ConvertSuperScript, t_lims_staff_signature, t_st_analysis_method, t_st_lab_sensory, t_st_qaqc_analysis_test, t_st_qaqc_scan, t_st_request_detail, t_st_request_detail_objective, t_st_request_header, t_st_special_test_receive |
| `usp_string_query_paging` | 2021-04-08 17:10:26 | 56 | DYNAMIC SQL, SELECT * |  |
| `usp_sw_swab_analysis_report` | 2026-01-06 09:35:28 | 80 | DYNAMIC SQL | t_lims_staff_signature, v_sw_swab_qaqc_analysis_test |
| `usp_sw_swab_receive_generate_running` | 2024-07-02 09:48:13 | 62 |  | t_sw_running_swab_plan, t_wms_rule |
| `usp_sw_waste_water_analysis_report` | 2024-11-08 13:34:17 | 68 |  | t_lims_staff_signature, t_sw_waste_water_qaqc_analysis_test, t_sw_waste_water_qaqc_scan, t_sw_waste_water_receive, v_sw_waste_water_qaqc_analysis_test |
| `usp_sw_waste_water_receive_generate_running` | 2024-07-02 09:48:13 | 63 |  | t_sw_running_waste_water_receive, t_wms_rule |
| `usp_transaction_log_master` | 2020-07-30 17:33:10 | 69 |  | t_com_tran_log, t_com_transaction, usp_get_application_name |

## Scalar functions (35)

| Name | Modified | Lines | Flags | References |
|---|---|---:|---|---|
| `CalProductivity` | 2023-03-10 12:44:01 | 44 |  | t_lims_worker_per_day |
| `ConvertCodeProduction` | 2024-09-27 15:44:10 | 42 |  | t_lims_code_day |
| `ConvertSuperScript` | 2023-03-27 11:23:53 | 41 |  |  |
| `ConvertToFloat` | 2023-03-09 16:08:20 | 44 |  |  |
| `IsInteger` | 2021-08-03 23:55:03 | 16 |  |  |
| `fnNumberToWords` | 2021-08-03 23:55:03 | 86 |  | fnNumberToWords |
| `fn_diagramobjects` | 2021-08-03 23:55:03 | 47 |  |  |
| `usf_GetRuleValue` | 2021-08-03 23:55:03 | 41 |  | t_wms_rule, v_wms_wh_rule |
| `usf_check_inventory` | 2021-08-03 23:55:03 | 31 |  | t_wms_inventory |
| `usf_check_inventory_attribute` | 2021-08-03 23:55:03 | 29 |  | t_wms_inventory_attribute |
| `usf_check_inventory_attribute_by_allcontrol` | 2021-08-03 23:55:03 | 33 |  | t_wms_inventory_attribute |
| `usf_check_quantity_value` | 2021-08-03 23:55:03 | 47 |  |  |
| `usf_count_external_generate_running_order` | 2021-08-03 23:55:03 | 26 |  | t_wms_count_plan_master_external, t_wms_rule |
| `usf_count_total_box` | 2021-08-03 23:55:03 | 31 |  | t_wms_outbound_master, t_wms_outbound_pack_detail |
| `usf_find_get_serial_receipt` | 2021-08-03 23:55:03 | 33 |  | t_wms_receipt_detail |
| `usf_find_judgement_by_document` | 2024-01-24 16:36:40 | 32 |  | t_nc_document_item, t_nc_document_item_judgement |
| `usf_find_outbound_order_allocate` | 2021-08-03 23:55:03 | 42 |  | t_wms_outbound_detail, t_wms_outbound_master, t_wms_outbound_pick_detail, t_wms_outbound_pick_master |
| `usf_find_outbound_order_number` | 2021-08-03 23:55:03 | 56 | CURSOR | t_wms_outbound_master, v_wms_outbound_comment |
| `usf_find_quantity_by_document` | 2024-01-24 16:36:38 | 35 |  | t_nc_document_item, t_nc_document_item_judgement |
| `usf_generate_running_number` | 2021-08-03 23:55:03 | 40 |  |  |
| `usf_get_HostInterfaceID` | 2021-08-03 23:55:03 | 33 |  | t_com_interface_running |
| `usf_get_app_locale_text_value` | 2021-08-03 23:55:03 | 50 |  | t_com_resource_detail, t_com_resource_master |
| `usf_get_locale_id` | 2021-08-03 23:55:03 | 18 |  | WM3_Security..t_com_locale, WM3_Security..t_com_user |
| `usf_get_locale_text_value` | 2021-08-03 23:55:03 | 48 |  | t_com_resource_detail, t_com_resource_master |
| `usf_get_month_name` | 2021-08-03 23:55:03 | 71 |  |  |
| `usf_get_resouce_value` | 2021-08-03 23:55:03 | 66 |  | t_com_resource_detail, t_com_resource_master |
| `usf_get_wms_inventory_attribute_type` | 2021-08-03 23:55:03 | 25 |  | t_wms_inventory_attribute_type |
| `usf_lims_bulk_analysis_all_method` | 2025-10-22 13:12:22 | 116 |  | t_lims_qaqc_analysis_test_bulk |
| `usf_lims_fg_analysis_all_method` | 2025-10-22 13:11:07 | 116 |  | t_lims_qaqc_analysis_test_fg |
| `usf_lims_rm_analysis_all_method` | 2025-10-22 13:12:51 | 116 |  | t_lims_qaqc_analysis_test |
| `usf_nc_find_conclusion_approve` | 2024-01-24 16:36:36 | 51 | CURSOR | t_nc_document_item_judgement_building_approve |
| `usf_nc_find_location_by_document` | 2024-01-24 16:36:34 | 28 |  | t_nc_document_item |
| `usf_nc_find_nc_verification_approve` | 2024-01-24 16:36:31 | 51 | CURSOR | t_nc_document_item_judgement_building_approve |
| `usf_number_to_thai_baht` | 2021-08-03 23:55:03 | 138 |  |  |
| `usf_pick_qty_more_order_qty` | 2021-08-03 23:55:03 | 76 |  | v_wms_item_uom, v_wms_outbound_pick_detail |

## Table-valued functions (2)

| Name | Modified | Lines | Flags | References |
|---|---|---:|---|---|
| `SplitString` | 2019-11-28 10:29:30 | 41 |  |  |
| `fn_calculator_volume` | 2019-11-28 10:29:30 | 45 |  | t_wms_item_uom |

## Inline table-valued functions (1)

| Name | Modified | Lines | Flags | References |
|---|---|---:|---|---|
| `usf_lims_rm_analysis_all_method_inline` | 2026-02-12 11:16:20 | 72 |  | t_lims_qaqc_analysis_test |

## Triggers (4)

| Name | Modified | Lines | Flags | References |
|---|---|---:|---|---|
| `tr_create_transaction_for_warehouse` | 2021-05-25 15:38:07 | 102 | CURSOR, ON t_wms_wh | inserted, t_com_process_log, t_com_transaction |
| `trg_t_sw_lab_chemical_bod_Insert` | 2026-04-07 15:27:08 | 75 | ON t_sw_lab_chemical_bod | inserted, t_iqc_standard_bod |
| `trg_t_sw_lab_chemical_cod_Insert` | 2026-04-07 15:27:08 | 58 | ON t_sw_lab_chemical_cod | inserted, t_iqc_standard_cod |
| `trg_t_sw_lab_chemical_oil_Insert` | 2026-04-07 15:27:08 | 36 | ON t_sw_lab_chemical_oil | inserted, t_iqc_standard_oil |
