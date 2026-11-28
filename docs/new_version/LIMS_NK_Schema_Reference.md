# LIMS_NK Database - Schema Reference

> Source: SQL Server `10.10.60.117`, database `LIMS_NK` (SQL Server 2019 Developer, compatibility level 120, collation `Thai_CI_AS`, recovery SIMPLE).  
> Extracted: 2026-11-25 via read-only catalog queries (`sys.*` views and DMVs). No object in the source database was modified.  
> Usage statistics (index seeks/scans) are cumulative since the last SQL Server restart on 2026-03-10.

Related documents: [LIMS_NK_Normalization_Tuning_Analysis.md](LIMS_NK_Normalization_Tuning_Analysis.md), [LIMS_NK_Programmability.md](LIMS_NK_Programmability.md), [LIMS_NK_Module_Definitions.sql](LIMS_NK_Module_Definitions.sql)

## 1. Summary

| Item | Count |
|---|---:|
| User tables | 506 |
| Columns (tables) | 8,976 |
| Views | 126 |
| Stored procedures | 75 |
| Functions (scalar / TVF / inline) | 35 / 2 / 1 |
| Triggers | 4 |
| Foreign keys | 378 |
| Indexes (clustered / nonclustered / heap) | 452 / 132 / 54 |
| Tables without primary key | 15 |
| Empty tables (0 rows) | 144 |
| Total reserved size | 2,369 MB |
| Total rows | 4,390,114 |

## 2. Tables by module

| Module | Tables | Empty | Rows | Size (MB) |
|---|---:|---:|---:|---:|
| LIMS - FG lab results | 46 | 27 | 81,838 | 31.0 |
| LIMS - RM lab results | 44 | 7 | 309,072 | 132.4 |
| LIMS - Bulk/IP lab results | 42 | 20 | 162,380 | 58.9 |
| Common framework | 37 | 14 | 14,192 | 8.0 |
| Master data (WMS heritage) | 31 | 14 | 6,369 | 7.9 |
| Special Test - Swab/Waste-water lab | 30 | 14 | 343 | 1.1 |
| Swab & Waste-water - lab results | 30 | 0 | 23,038 | 9.1 |
| WMS host interface | 28 | 24 | 538 | 1.0 |
| Special Test - lab results | 27 | 6 | 2,327 | 2.0 |
| Swab & Waste-water - workflow / master | 25 | 1 | 167,987 | 49.8 |
| LIMS - Master / config | 24 | 4 | 44,564 | 17.4 |
| NC - Non-conformance | 22 | 1 | 7,839 | 65.5 |
| LIMS - Receive / QAQC workflow | 20 | 1 | 3,531,797 | 1,959.2 |
| IQC - instrument & standard checks | 20 | 0 | 295 | 1.4 |
| Special Test - request / workflow / master | 20 | 1 | 22,868 | 10.3 |
| Interface / OCR | 15 | 8 | 1,927 | 3.3 |
| Temp / legacy / other | 14 | 2 | 2,518 | 3.4 |
| Inventory - reserve sample | 12 | 0 | 128 | 2.5 |
| Instrument interface (LabX staging) | 11 | 0 | 4,637 | 2.3 |
| LIMS - COA | 8 | 0 | 5,457 | 2.4 |

### 2.1 Largest tables

| # | Table | Rows | Size (MB) | Columns |
|---:|---|---:|---:|---:|
| 1 | `t_lims_transaction` | 1,475,620 | 1,105.5 | 22 |
| 2 | `t_lims_qaqc_analysis_test` | 196,962 | 118.7 | 30 |
| 3 | `t_lims_qaqc_process_control_bulk_transaction` | 459,258 | 103.6 | 11 |
| 4 | `t_lims_qaqc_process_control_bulk_test` | 170,513 | 87.8 | 26 |
| 5 | `t_lims_inbound_receive_fg` | 51,132 | 85.5 | 51 |
| 6 | `t_lims_qaqc_analysis_transaction` | 265,271 | 65.6 | 12 |
| 7 | `t_lims_qaqc_process_control_fg_test` | 118,329 | 59.8 | 26 |
| 8 | `t_lims_qaqc_analysis_test_bulk` | 128,139 | 57.0 | 30 |
| 9 | `t_lims_inbound_receive` | 37,078 | 53.2 | 40 |
| 10 | `t_lims_qaqc_analysis_test_fg` | 67,502 | 50.9 | 30 |
| 11 | `t_lims_qaqc_analysis_transaction_bulk` | 220,587 | 50.3 | 12 |
| 12 | `t_nc_document_apporve_detail` | 4,250 | 47.8 | 25 |
| 13 | `t_lims_lab_packing_inspection_detail` | 82,791 | 44.3 | 93 |
| 14 | `t_lims_lab_sensory` | 76,688 | 36.2 | 29 |
| 15 | `t_lims_qaqc_process_control_fg_transaction` | 118,807 | 30.0 | 11 |
| 16 | `t_lims_bulk_lab_sensory` | 66,395 | 27.9 | 29 |
| 17 | `t_lims_qaqc_scan_fg` | 51,003 | 27.6 | 15 |
| 18 | `t_sw_transaction` | 75,068 | 22.5 | 15 |
| 19 | `t_lims_lab_packing_inspection` | 72,579 | 21.9 | 12 |
| 20 | `t_lims_qaqc_scan` | 34,070 | 20.5 | 31 |
| 21 | `t_lims_qaqc_analysis_transaction_fg` | 88,308 | 20.3 | 12 |
| 22 | `t_lims_fg_lab_sensory_cook_do` | 36,790 | 12.8 | 19 |
| 23 | `t_lims_documents` | 33,843 | 12.6 | 16 |
| 24 | `t_lims_inbound_receive_bulk` | 13,295 | 12.1 | 42 |
| 25 | `t_sw_qaqc_analysis_transaction` | 47,217 | 9.6 | 10 |
| 26 | `t_sw_swab_qaqc_analysis_test` | 21,923 | 9.2 | 29 |
| 27 | `t_nc_document_apporve` | 212 | 9.0 | 25 |
| 28 | `t_lims_interface_fg_to_wms` | 22,638 | 5.9 | 22 |
| 29 | `t_st_transaction` | 10,562 | 5.1 | 18 |
| 30 | `t_lims_qaqc_scan_bulk` | 13,279 | 4.9 | 15 |

### 2.2 Table index (all tables)

Code usage = branches under `D:\GitSource\LIMS_NK` (COA/Improve/Inventory/IQC) whose source (excluding EDMX/generated entity classes) references the table; DB = number of views/SPs/functions referencing it.

#### Common framework

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_com_adjustment_running`](#t_com_adjustment_running) | 0 | 0 | 3 | Y | - | 0 |
| [`t_com_api_control_screen`](#t_com_api_control_screen) | 475 | 200 | 27 | Y | - | 0 |
| [`t_com_api_control_screen_opt`](#t_com_api_control_screen_opt) | 34 | 72 | 13 | Y | - | 0 |
| [`t_com_api_control_type`](#t_com_api_control_type) | 8 | 72 | 2 | Y | - | 0 |
| [`t_com_api_function`](#t_com_api_function) | 19 | 72 | 14 | Y | - | 0 |
| [`t_com_api_mapping_parameter`](#t_com_api_mapping_parameter) | 1,561 | 264 | 4 | Y | - | 0 |
| [`t_com_barcode_format`](#t_com_barcode_format) | 18 | 72 | 9 | Y | - | 0 |
| [`t_com_combobox_item`](#t_com_combobox_item) | 534 | 200 | 12 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_com_config_barcode_service`](#t_com_config_barcode_service) | 1 | 72 | 6 | **N** | - | 0 |
| [`t_com_config_printer`](#t_com_config_printer) | 1 | 72 | 6 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_com_config_printer_group`](#t_com_config_printer_group) | 0 | 0 | 9 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_com_config_printer_group_mapping`](#t_com_config_printer_group_mapping) | 0 | 0 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_com_config_printer_server`](#t_com_config_printer_server) | 1 | 16 | 9 | **N** | - | 0 |
| [`t_com_controls`](#t_com_controls) | 0 | 0 | 15 | Y | - | 1 |
| [`t_com_interface`](#t_com_interface) | 1 | 72 | 4 | Y | - | 1 |
| [`t_com_interface_running`](#t_com_interface_running) | 15 | 72 | 3 | Y | - | 2 |
| [`t_com_locale`](#t_com_locale) | 2 | 216 | 8 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_com_location_color_setup`](#t_com_location_color_setup) | 0 | 0 | 8 | Y | - | 0 |
| [`t_com_location_size`](#t_com_location_size) | 0 | 0 | 6 | Y | - | 0 |
| [`t_com_manu_to_function`](#t_com_manu_to_function) | 25 | 72 | 9 | Y | - | 0 |
| [`t_com_print_barcode`](#t_com_print_barcode) | 4 | 72 | 10 | Y | - | 0 |
| [`t_com_print_barcode_serial`](#t_com_print_barcode_serial) | 0 | 0 | 9 | Y | - | 0 |
| [`t_com_process_log`](#t_com_process_log) | 124 | 336 | 15 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_com_process_screen_log`](#t_com_process_screen_log) | 0 | 0 | 27 | Y | - | 0 |
| [`t_com_reference_running`](#t_com_reference_running) | 21 | 72 | 3 | Y | - | 0 |
| [`t_com_report_manager`](#t_com_report_manager) | 89 | 144 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_com_report_mapping_para`](#t_com_report_mapping_para) | 2 | 144 | 8 | Y | Inventory | 0 |
| [`t_com_resource_detail`](#t_com_resource_detail) | 4,021 | 904 | 7 | Y | COA, IQC, Improve, Inventory | 9 |
| [`t_com_resource_master`](#t_com_resource_master) | 3,418 | 1,296 | 10 | Y | COA, IQC, Improve, Inventory | 9 |
| [`t_com_serial_running`](#t_com_serial_running) | 0 | 0 | 9 | Y | Inventory | 0 |
| [`t_com_style_device`](#t_com_style_device) | 0 | 0 | 38 | Y | - | 0 |
| [`t_com_tran_log`](#t_com_tran_log) | 528 | 2,512 | 66 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_com_transaction`](#t_com_transaction) | 3,290 | 1,168 | 16 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_com_web_control_screen`](#t_com_web_control_screen) | 0 | 0 | 23 | Y | - | 0 |
| [`t_com_web_control_screen_opt`](#t_com_web_control_screen_opt) | 0 | 0 | 12 | Y | - | 0 |
| [`t_com_web_control_type`](#t_com_web_control_type) | 0 | 0 | 2 | Y | - | 0 |
| [`t_com_web_function`](#t_com_web_function) | 0 | 0 | 7 | Y | - | 0 |

#### IQC - instrument & standard checks

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_iqc_acceptance_standard`](#t_iqc_acceptance_standard) | 19 | 72 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_duplicate_test`](#t_iqc_duplicate_test) | 31 | 72 | 30 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_instrument_balance_performance`](#t_iqc_instrument_balance_performance) | 23 | 72 | 38 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_instrument_biosensor`](#t_iqc_instrument_biosensor) | 1 | 72 | 38 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_instrument_ph`](#t_iqc_instrument_ph) | 3 | 72 | 32 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_machine_data`](#t_iqc_machine_data) | 27 | 72 | 10 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_micro_buffer`](#t_iqc_micro_buffer) | 16 | 72 | 26 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_micro_instrument`](#t_iqc_micro_instrument) | 1 | 72 | 31 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_micro_media`](#t_iqc_micro_media) | 2 | 72 | 23 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_qc_sample_data`](#t_iqc_qc_sample_data) | 9 | 72 | 20 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_qc_sample_data_detail`](#t_iqc_qc_sample_data_detail) | 33 | 72 | 26 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_scale_data`](#t_iqc_scale_data) | 24 | 72 | 13 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_standard_bod`](#t_iqc_standard_bod) | 80 | 72 | 34 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_iqc_standard_cod`](#t_iqc_standard_cod) | 3 | 72 | 27 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_iqc_standard_kf`](#t_iqc_standard_kf) | 3 | 72 | 29 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_standard_msg`](#t_iqc_standard_msg) | 6 | 72 | 27 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_standard_nacl`](#t_iqc_standard_nacl) | 5 | 72 | 26 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_standard_nt`](#t_iqc_standard_nt) | 2 | 72 | 26 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_iqc_standard_oil`](#t_iqc_standard_oil) | 2 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_iqc_standard_ph`](#t_iqc_standard_ph) | 5 | 72 | 24 | Y | COA, IQC, Improve, Inventory | 0 |

#### Instrument interface (LabX staging)

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_host_lims_lab_chemical_dry_basis`](#t_host_lims_lab_chemical_dry_basis) | 5 | 72 | 21 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_host_lims_lab_chemical_fat`](#t_host_lims_lab_chemical_fat) | 37 | 72 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_host_lims_lab_chemical_kf`](#t_host_lims_lab_chemical_kf) | 14 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_host_lims_lab_chemical_lod`](#t_host_lims_lab_chemical_lod) | 138 | 72 | 21 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_host_lims_lab_chemical_moisture`](#t_host_lims_lab_chemical_moisture) | 61 | 72 | 21 | Y | COA, IQC | 0 |
| [`t_host_lims_lab_chemical_msg`](#t_host_lims_lab_chemical_msg) | 16 | 72 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_host_lims_lab_chemical_nacl`](#t_host_lims_lab_chemical_nacl) | 72 | 72 | 18 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_host_lims_lab_chemical_nacl_weight`](#t_host_lims_lab_chemical_nacl_weight) | 2,062 | 904 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_host_lims_lab_chemical_ph`](#t_host_lims_lab_chemical_ph) | 1,758 | 776 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_host_lims_lab_chemical_ph_meter`](#t_host_lims_lab_chemical_ph_meter) | 52 | 72 | 13 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_host_lims_lab_repeateability_test`](#t_host_lims_lab_repeateability_test) | 422 | 72 | 11 | Y | COA, IQC, Improve, Inventory | 0 |

#### Interface / OCR

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_interface_datamap_detail`](#t_interface_datamap_detail) | 0 | 0 | 17 | Y | - | 0 |
| [`t_interface_datamap_header`](#t_interface_datamap_header) | 0 | 0 | 12 | Y | - | 0 |
| [`t_interface_datamap_require`](#t_interface_datamap_require) | 0 | 0 | 6 | Y | - | 0 |
| [`t_interface_folder`](#t_interface_folder) | 0 | 0 | 14 | Y | - | 0 |
| [`t_interface_general`](#t_interface_general) | 0 | 0 | 6 | Y | - | 0 |
| [`t_interface_lims_labx_folder`](#t_interface_lims_labx_folder) | 11 | 72 | 5 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_interface_lims_ocr_callback`](#t_interface_lims_ocr_callback) | 30 | 344 | 10 | Y | COA | 1 |
| [`t_interface_lims_ocr_config_api`](#t_interface_lims_ocr_config_api) | 1 | 72 | 28 | Y | COA | 0 |
| [`t_interface_lims_ocr_log`](#t_interface_lims_ocr_log) | 50 | 744 | 19 | Y | COA | 0 |
| [`t_interface_lims_ocr_result`](#t_interface_lims_ocr_result) | 30 | 568 | 23 | Y | COA | 1 |
| [`t_interface_lims_ocr_result_item`](#t_interface_lims_ocr_result_item) | 302 | 352 | 11 | Y | COA | 1 |
| [`t_interface_process`](#t_interface_process) | 0 | 0 | 23 | Y | - | 0 |
| [`t_interface_process_log_execute`](#t_interface_process_log_execute) | 1,503 | 1,224 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_interface_process_log_result`](#t_interface_process_log_result) | 0 | 0 | 11 | Y | - | 1 |
| [`t_interface_running_number`](#t_interface_running_number) | 0 | 0 | 7 | Y | - | 0 |

#### Inventory - reserve sample

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_inv_disposal_request`](#t_inv_disposal_request) | 4 | 216 | 31 | Y | Inventory | 0 |
| [`t_inv_disposal_request_detail`](#t_inv_disposal_request_detail) | 4 | 216 | 23 | Y | Inventory | 0 |
| [`t_inv_issue_request`](#t_inv_issue_request) | 9 | 216 | 32 | Y | Inventory | 0 |
| [`t_inv_issue_request_detail`](#t_inv_issue_request_detail) | 12 | 216 | 29 | Y | Inventory | 0 |
| [`t_inv_label_print_log`](#t_inv_label_print_log) | 5 | 144 | 14 | Y | Inventory | 0 |
| [`t_inv_location`](#t_inv_location) | 4 | 216 | 19 | Y | Inventory | 0 |
| [`t_inv_location_group`](#t_inv_location_group) | 1 | 144 | 10 | Y | Inventory | 1 |
| [`t_inv_location_group_item`](#t_inv_location_group_item) | 2 | 144 | 14 | Y | Inventory | 0 |
| [`t_inv_reserve_pack`](#t_inv_reserve_pack) | 7 | 288 | 27 | Y | Inventory | 1 |
| [`t_inv_reserve_sample`](#t_inv_reserve_sample) | 12 | 432 | 46 | Y | Inventory | 1 |
| [`t_inv_running_document`](#t_inv_running_document) | 6 | 144 | 13 | Y | Inventory | 0 |
| [`t_inv_transaction`](#t_inv_transaction) | 62 | 144 | 21 | Y | Inventory | 0 |

#### LIMS - Bulk/IP lab results

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_lims_bulk_lab_chemical_brix`](#t_lims_bulk_lab_chemical_brix) | 0 | 0 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_dry_basis`](#t_lims_bulk_lab_chemical_dry_basis) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_fat`](#t_lims_bulk_lab_chemical_fat) | 893 | 392 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_islb`](#t_lims_bulk_lab_chemical_islb) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_kf`](#t_lims_bulk_lab_chemical_kf) | 183 | 200 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_lod`](#t_lims_bulk_lab_chemical_lod) | 12,377 | 4,040 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_moisture`](#t_lims_bulk_lab_chemical_moisture) | 0 | 0 | 16 | Y | COA, IQC, Improve | 0 |
| [`t_lims_bulk_lab_chemical_msg`](#t_lims_bulk_lab_chemical_msg) | 11,426 | 3,592 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_nacl`](#t_lims_bulk_lab_chemical_nacl) | 1,169 | 584 | 20 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_ntg`](#t_lims_bulk_lab_chemical_ntg) | 126 | 200 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_ph`](#t_lims_bulk_lab_chemical_ph) | 492 | 264 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_pt`](#t_lims_bulk_lab_chemical_pt) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_pt_ingredients`](#t_lims_bulk_lab_chemical_pt_ingredients) | 0 | 0 | 18 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_sd`](#t_lims_bulk_lab_chemical_sd) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_chemical_tsugar`](#t_lims_bulk_lab_chemical_tsugar) | 15 | 72 | 22 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_bacillus`](#t_lims_bulk_lab_microbio_bacillus) | 12,266 | 4,424 | 21 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_c_perfringens_cfu`](#t_lims_bulk_lab_microbio_c_perfringens_cfu) | 1,532 | 776 | 23 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_c_perfringens_nd`](#t_lims_bulk_lab_microbio_c_perfringens_nd) | 4,579 | 1,480 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_coliform_cfu`](#t_lims_bulk_lab_microbio_coliform_cfu) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_coliform_mpn`](#t_lims_bulk_lab_microbio_coliform_mpn) | 0 | 0 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_coliform_nd`](#t_lims_bulk_lab_microbio_coliform_nd) | 0 | 0 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_ecoli_cfu`](#t_lims_bulk_lab_microbio_ecoli_cfu) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_ecoli_mpn`](#t_lims_bulk_lab_microbio_ecoli_mpn) | 12,266 | 3,464 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_ecoli_nd`](#t_lims_bulk_lab_microbio_ecoli_nd) | 0 | 0 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_mold`](#t_lims_bulk_lab_microbio_mold) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_mpn_standard`](#t_lims_bulk_lab_microbio_mpn_standard) | 0 | 0 | 5 | Y | - | 0 |
| [`t_lims_bulk_lab_microbio_s_aureus_cfu`](#t_lims_bulk_lab_microbio_s_aureus_cfu) | 5,547 | 1,800 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_s_aureus_nd`](#t_lims_bulk_lab_microbio_s_aureus_nd) | 562 | 264 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_salmonella`](#t_lims_bulk_lab_microbio_salmonella) | 6,107 | 1,736 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_tpc`](#t_lims_bulk_lab_microbio_tpc) | 12,266 | 3,784 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_tpc_swab`](#t_lims_bulk_lab_microbio_tpc_swab) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_yeast`](#t_lims_bulk_lab_microbio_yeast) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_microbio_yeast_mold`](#t_lims_bulk_lab_microbio_yeast_mold) | 12,264 | 3,656 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_sensory`](#t_lims_bulk_lab_sensory) | 66,395 | 28,616 | 29 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_bulk_lab_sensory_appearance`](#t_lims_bulk_lab_sensory_appearance) | 0 | 0 | 29 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_bulk_lab_sensory_checklist`](#t_lims_bulk_lab_sensory_checklist) | 51 | 72 | 18 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_sensory_color`](#t_lims_bulk_lab_sensory_color) | 0 | 0 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_bulk_lab_sensory_color_a`](#t_lims_bulk_lab_sensory_color_a) | 703 | 328 | 14 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_bulk_lab_sensory_color_b`](#t_lims_bulk_lab_sensory_color_b) | 482 | 200 | 14 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_bulk_lab_sensory_color_l`](#t_lims_bulk_lab_sensory_color_l) | 679 | 328 | 14 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_bulk_lab_sensory_flavor`](#t_lims_bulk_lab_sensory_flavor) | 0 | 0 | 29 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_bulk_lab_sensory_odour`](#t_lims_bulk_lab_sensory_odour) | 0 | 0 | 29 | Y | COA, IQC, Improve, Inventory | 2 |

#### LIMS - COA

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_lims_coa`](#t_lims_coa) | 1,383 | 840 | 37 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_coa_additional_list`](#t_lims_coa_additional_list) | 3,124 | 904 | 15 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_coa_additional_master`](#t_lims_coa_additional_master) | 178 | 72 | 13 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_coa_mapping_item`](#t_lims_coa_mapping_item) | 69 | 200 | 10 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_coa_parameter`](#t_lims_coa_parameter) | 133 | 72 | 9 | Y | COA | 1 |
| [`t_lims_coa_parameter_mapping`](#t_lims_coa_parameter_mapping) | 67 | 72 | 9 | Y | COA | 1 |
| [`t_lims_manage_coa_additional`](#t_lims_manage_coa_additional) | 257 | 200 | 16 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_manage_coa_parameter`](#t_lims_manage_coa_parameter) | 246 | 72 | 14 | Y | COA | 1 |

#### LIMS - FG lab results

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_lims_fg_lab_chemical_brix`](#t_lims_fg_lab_chemical_brix) | 0 | 0 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_dry_basis`](#t_lims_fg_lab_chemical_dry_basis) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_fat`](#t_lims_fg_lab_chemical_fat) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_islb`](#t_lims_fg_lab_chemical_islb) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_kf`](#t_lims_fg_lab_chemical_kf) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_lod`](#t_lims_fg_lab_chemical_lod) | 744 | 392 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_moisture`](#t_lims_fg_lab_chemical_moisture) | 0 | 0 | 16 | Y | COA, IQC, Improve | 0 |
| [`t_lims_fg_lab_chemical_msg`](#t_lims_fg_lab_chemical_msg) | 124 | 200 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_nacl`](#t_lims_fg_lab_chemical_nacl) | 7,439 | 2,760 | 20 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_ntg`](#t_lims_fg_lab_chemical_ntg) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_ph`](#t_lims_fg_lab_chemical_ph) | 7,563 | 2,632 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_pt`](#t_lims_fg_lab_chemical_pt) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_pt_ingredients`](#t_lims_fg_lab_chemical_pt_ingredients) | 0 | 0 | 18 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_sd`](#t_lims_fg_lab_chemical_sd) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_chemical_tsugar`](#t_lims_fg_lab_chemical_tsugar) | 0 | 0 | 22 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_bacillus`](#t_lims_fg_lab_microbio_bacillus) | 3,991 | 1,864 | 21 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_c_perfringens_cfu`](#t_lims_fg_lab_microbio_c_perfringens_cfu) | 1,238 | 712 | 23 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_c_perfringens_nd`](#t_lims_fg_lab_microbio_c_perfringens_nd) | 85 | 200 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_coliform_cfu`](#t_lims_fg_lab_microbio_coliform_cfu) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_coliform_mpn`](#t_lims_fg_lab_microbio_coliform_mpn) | 0 | 0 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_coliform_nd`](#t_lims_fg_lab_microbio_coliform_nd) | 0 | 0 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_ecoli_cfu`](#t_lims_fg_lab_microbio_ecoli_cfu) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_ecoli_mpn`](#t_lims_fg_lab_microbio_ecoli_mpn) | 5,700 | 1,992 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_ecoli_nd`](#t_lims_fg_lab_microbio_ecoli_nd) | 0 | 0 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_mold`](#t_lims_fg_lab_microbio_mold) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_mpn_standard`](#t_lims_fg_lab_microbio_mpn_standard) | 0 | 0 | 5 | Y | - | 0 |
| [`t_lims_fg_lab_microbio_s_aureus_cfu`](#t_lims_fg_lab_microbio_s_aureus_cfu) | 956 | 456 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_s_aureus_nd`](#t_lims_fg_lab_microbio_s_aureus_nd) | 368 | 200 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_salmonella`](#t_lims_fg_lab_microbio_salmonella) | 1,322 | 520 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_tpc`](#t_lims_fg_lab_microbio_tpc) | 5,700 | 2,120 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_tpc_swab`](#t_lims_fg_lab_microbio_tpc_swab) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_yeast`](#t_lims_fg_lab_microbio_yeast) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_microbio_yeast_mold`](#t_lims_fg_lab_microbio_yeast_mold) | 5,696 | 2,056 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_sensory`](#t_lims_fg_lab_sensory) | 3,838 | 2,120 | 29 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_fg_lab_sensory_appearance`](#t_lims_fg_lab_sensory_appearance) | 0 | 0 | 29 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_fg_lab_sensory_checklist`](#t_lims_fg_lab_sensory_checklist) | 6 | 72 | 18 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_sensory_checklist_cook_do`](#t_lims_fg_lab_sensory_checklist_cook_do) | 6 | 72 | 8 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_sensory_checklist_quick_meal`](#t_lims_fg_lab_sensory_checklist_quick_meal) | 2 | 72 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_sensory_color`](#t_lims_fg_lab_sensory_color) | 0 | 0 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_fg_lab_sensory_color_a`](#t_lims_fg_lab_sensory_color_a) | 0 | 0 | 14 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_fg_lab_sensory_color_b`](#t_lims_fg_lab_sensory_color_b) | 0 | 0 | 14 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_fg_lab_sensory_color_l`](#t_lims_fg_lab_sensory_color_l) | 0 | 0 | 14 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_fg_lab_sensory_cook_do`](#t_lims_fg_lab_sensory_cook_do) | 36,790 | 13,064 | 19 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_fg_lab_sensory_flavor`](#t_lims_fg_lab_sensory_flavor) | 0 | 0 | 29 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_fg_lab_sensory_odour`](#t_lims_fg_lab_sensory_odour) | 0 | 0 | 29 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_fg_lab_sensory_quick_meal`](#t_lims_fg_lab_sensory_quick_meal) | 270 | 200 | 23 | Y | COA, IQC, Improve, Inventory | 2 |

#### LIMS - Master / config

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_lims_Update_bulk_Seq`](#t_lims_update_bulk_seq) | 267 | 72 | 3 | **N** | - | 0 |
| [`t_lims_analysis_method`](#t_lims_analysis_method) | 244 | 200 | 14 | Y | COA, IQC, Improve, Inventory | 32 |
| [`t_lims_code_day`](#t_lims_code_day) | 31 | 72 | 3 | Y | - | 1 |
| [`t_lims_documents`](#t_lims_documents) | 33,843 | 12,936 | 16 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_halal`](#t_lims_halal) | 0 | 0 | 22 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_manage_method_item`](#t_lims_manage_method_item) | 5,955 | 2,120 | 41 | Y | COA, IQC, Improve, Inventory | 34 |
| [`t_lims_manage_process_control`](#t_lims_manage_process_control) | 1,008 | 592 | 14 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_manufacturer`](#t_lims_manufacturer) | 64 | 200 | 35 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_master_file`](#t_lims_master_file) | 3 | 72 | 8 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_packing_machine`](#t_lims_packing_machine) | 20 | 72 | 9 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_prefix_limit`](#t_lims_prefix_limit) | 10 | 72 | 10 | Y | COA, IQC, Improve, Inventory | 12 |
| [`t_lims_process_control`](#t_lims_process_control) | 176 | 200 | 9 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_qmr_signature`](#t_lims_qmr_signature) | 1 | 72 | 12 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_running_lot_bulk`](#t_lims_running_lot_bulk) | 1,731 | 392 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_running_lot_fg`](#t_lims_running_lot_fg) | 1,151 | 264 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_running_rm`](#t_lims_running_rm) | 1 | 72 | 4 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_selection_status`](#t_lims_selection_status) | 7 | 72 | 10 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_staff_signature`](#t_lims_staff_signature) | 16 | 72 | 15 | Y | COA, IQC, Improve, Inventory | 5 |
| [`t_lims_test_group`](#t_lims_test_group) | 0 | 0 | 10 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_uom`](#t_lims_uom) | 9 | 72 | 11 | Y | COA, IQC, Improve, Inventory | 3 |
| [`t_lims_upload_document`](#t_lims_upload_document) | 23 | 72 | 8 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_validation_data`](#t_lims_validation_data) | 0 | 0 | 28 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_validation_header`](#t_lims_validation_header) | 0 | 0 | 10 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_worker_per_day`](#t_lims_worker_per_day) | 4 | 72 | 6 | Y | COA, IQC, Improve, Inventory | 1 |

#### LIMS - RM lab results

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_lims_lab_chemical_brix`](#t_lims_lab_chemical_brix) | 388 | 136 | 12 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_chemical_dry_basis`](#t_lims_lab_chemical_dry_basis) | 33 | 72 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_chemical_fat`](#t_lims_lab_chemical_fat) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_chemical_islb`](#t_lims_lab_chemical_islb) | 77 | 200 | 16 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_chemical_kf`](#t_lims_lab_chemical_kf) | 645 | 328 | 16 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_chemical_lod`](#t_lims_lab_chemical_lod) | 8,653 | 3,208 | 16 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_chemical_moisture`](#t_lims_lab_chemical_moisture) | 0 | 0 | 16 | Y | COA, IQC, Improve | 0 |
| [`t_lims_lab_chemical_msg`](#t_lims_lab_chemical_msg) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_chemical_nacl`](#t_lims_lab_chemical_nacl) | 1,228 | 648 | 20 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_chemical_ntg`](#t_lims_lab_chemical_ntg) | 53 | 200 | 17 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_chemical_ph`](#t_lims_lab_chemical_ph) | 453 | 264 | 15 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_chemical_pt`](#t_lims_lab_chemical_pt) | 388 | 200 | 16 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_chemical_pt_ingredients`](#t_lims_lab_chemical_pt_ingredients) | 33 | 72 | 18 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_chemical_sd`](#t_lims_lab_chemical_sd) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_chemical_tsugar`](#t_lims_lab_chemical_tsugar) | 0 | 0 | 22 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_lims_lab_microbio_bacillus`](#t_lims_lab_microbio_bacillus) | 8,059 | 3,400 | 21 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_c_perfringens_cfu`](#t_lims_lab_microbio_c_perfringens_cfu) | 1,884 | 968 | 23 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_c_perfringens_nd`](#t_lims_lab_microbio_c_perfringens_nd) | 2,182 | 840 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_coliform_cfu`](#t_lims_lab_microbio_coliform_cfu) | 882 | 456 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_coliform_mpn`](#t_lims_lab_microbio_coliform_mpn) | 832 | 392 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_coliform_nd`](#t_lims_lab_microbio_coliform_nd) | 174 | 200 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_ecoli_cfu`](#t_lims_lab_microbio_ecoli_cfu) | 832 | 392 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_ecoli_mpn`](#t_lims_lab_microbio_ecoli_mpn) | 9,253 | 3,080 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_ecoli_nd`](#t_lims_lab_microbio_ecoli_nd) | 0 | 0 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_mold`](#t_lims_lab_microbio_mold) | 52 | 200 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_mpn_standard`](#t_lims_lab_microbio_mpn_standard) | 64 | 72 | 5 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_s_aureus_cfu`](#t_lims_lab_microbio_s_aureus_cfu) | 2,867 | 1,160 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_s_aureus_nd`](#t_lims_lab_microbio_s_aureus_nd) | 1,720 | 712 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_salmonella`](#t_lims_lab_microbio_salmonella) | 4,411 | 1,480 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_tpc`](#t_lims_lab_microbio_tpc) | 11,642 | 4,104 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_tpc_swab`](#t_lims_lab_microbio_tpc_swab) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_yeast`](#t_lims_lab_microbio_yeast) | 52 | 200 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_microbio_yeast_mold`](#t_lims_lab_microbio_yeast_mold) | 9,986 | 3,528 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_packing_inspection`](#t_lims_lab_packing_inspection) | 72,579 | 22,408 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_packing_inspection_detail`](#t_lims_lab_packing_inspection_detail) | 82,791 | 45,384 | 93 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_lab_sensory`](#t_lims_lab_sensory) | 76,688 | 37,064 | 29 | Y | COA, IQC, Improve, Inventory | 7 |
| [`t_lims_lab_sensory_appearance`](#t_lims_lab_sensory_appearance) | 150 | 136 | 29 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_lab_sensory_checklist`](#t_lims_lab_sensory_checklist) | 243 | 200 | 18 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_sensory_color`](#t_lims_lab_sensory_color) | 3,372 | 968 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_lab_sensory_color_a`](#t_lims_lab_sensory_color_a) | 1,942 | 840 | 14 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_lab_sensory_color_b`](#t_lims_lab_sensory_color_b) | 1,942 | 840 | 14 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_lab_sensory_color_l`](#t_lims_lab_sensory_color_l) | 2,222 | 968 | 14 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_lims_lab_sensory_flavor`](#t_lims_lab_sensory_flavor) | 150 | 136 | 29 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_lims_lab_sensory_odour`](#t_lims_lab_sensory_odour) | 150 | 136 | 29 | Y | COA, IQC, Improve, Inventory | 2 |

#### LIMS - Receive / QAQC workflow

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_lims_inbound_receive`](#t_lims_inbound_receive) | 37,078 | 54,488 | 40 | Y | COA, IQC, Improve, Inventory | 17 |
| [`t_lims_inbound_receive_bulk`](#t_lims_inbound_receive_bulk) | 13,295 | 12,392 | 42 | Y | COA, IQC, Improve, Inventory | 12 |
| [`t_lims_inbound_receive_fg`](#t_lims_inbound_receive_fg) | 51,132 | 87,520 | 51 | Y | COA, IQC, Improve, Inventory | 21 |
| [`t_lims_interface_fg_to_wms`](#t_lims_interface_fg_to_wms) | 22,638 | 6,024 | 22 | **N** | - | 1 |
| [`t_lims_qaqc_analysis_test`](#t_lims_qaqc_analysis_test) | 196,962 | 121,568 | 30 | Y | COA, IQC, Improve, Inventory | 23 |
| [`t_lims_qaqc_analysis_test_bulk`](#t_lims_qaqc_analysis_test_bulk) | 128,139 | 58,320 | 30 | Y | COA, IQC, Improve, Inventory | 17 |
| [`t_lims_qaqc_analysis_test_fg`](#t_lims_qaqc_analysis_test_fg) | 67,502 | 52,072 | 30 | Y | COA, IQC, Improve, Inventory | 22 |
| [`t_lims_qaqc_analysis_transaction`](#t_lims_qaqc_analysis_transaction) | 265,271 | 67,144 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_qaqc_analysis_transaction_bulk`](#t_lims_qaqc_analysis_transaction_bulk) | 220,587 | 51,528 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_qaqc_analysis_transaction_fg`](#t_lims_qaqc_analysis_transaction_fg) | 88,308 | 20,744 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_qaqc_coa_parameter_test`](#t_lims_qaqc_coa_parameter_test) | 0 | 72 | 26 | Y | COA | 1 |
| [`t_lims_qaqc_coa_parameter_transaction`](#t_lims_qaqc_coa_parameter_transaction) | 6 | 72 | 11 | Y | COA | 1 |
| [`t_lims_qaqc_process_control_bulk_test`](#t_lims_qaqc_process_control_bulk_test) | 170,513 | 89,952 | 26 | Y | COA, IQC, Improve, Inventory | 3 |
| [`t_lims_qaqc_process_control_bulk_transaction`](#t_lims_qaqc_process_control_bulk_transaction) | 459,258 | 106,056 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_qaqc_process_control_fg_test`](#t_lims_qaqc_process_control_fg_test) | 118,329 | 61,208 | 26 | Y | COA, IQC, Improve, Inventory | 3 |
| [`t_lims_qaqc_process_control_fg_transaction`](#t_lims_qaqc_process_control_fg_transaction) | 118,807 | 30,728 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_lims_qaqc_scan`](#t_lims_qaqc_scan) | 34,070 | 21,008 | 31 | Y | COA, IQC, Improve, Inventory | 16 |
| [`t_lims_qaqc_scan_bulk`](#t_lims_qaqc_scan_bulk) | 13,279 | 5,064 | 15 | Y | COA, IQC, Improve, Inventory | 15 |
| [`t_lims_qaqc_scan_fg`](#t_lims_qaqc_scan_fg) | 51,003 | 28,304 | 15 | Y | COA, IQC, Improve, Inventory | 20 |
| [`t_lims_transaction`](#t_lims_transaction) | 1,475,620 | 1,131,984 | 22 | Y | COA, IQC, Improve, Inventory | 1 |

#### Master data (WMS heritage)

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_wms_category`](#t_wms_category) | 6 | 288 | 9 | Y | COA, IQC, Improve, Inventory | 33 |
| [`t_wms_email`](#t_wms_email) | 0 | 0 | 7 | Y | - | 0 |
| [`t_wms_item`](#t_wms_item) | 884 | 1,984 | 49 | Y | COA, IQC, Improve, Inventory | 45 |
| [`t_wms_item_bom`](#t_wms_item_bom) | 0 | 0 | 20 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_wms_item_bom_detail`](#t_wms_item_bom_detail) | 0 | 0 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_wms_item_bulk`](#t_wms_item_bulk) | 0 | 0 | 30 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_wms_item_bulk_fg`](#t_wms_item_bulk_fg) | 142 | 72 | 7 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_wms_item_bulk_rm`](#t_wms_item_bulk_rm) | 0 | 0 | 9 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_wms_item_category`](#t_wms_item_category) | 0 | 0 | 10 | Y | - | 0 |
| [`t_wms_item_crossref`](#t_wms_item_crossref) | 0 | 72 | 10 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_wms_item_fg`](#t_wms_item_fg) | 1 | 72 | 28 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_wms_item_fg_rm`](#t_wms_item_fg_rm) | 0 | 0 | 7 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_wms_item_pm`](#t_wms_item_pm) | 0 | 0 | 36 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_wms_item_qa`](#t_wms_item_qa) | 0 | 0 | 31 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_wms_item_rm`](#t_wms_item_rm) | 1,006 | 1,520 | 48 | Y | COA, IQC, Improve, Inventory | 44 |
| [`t_wms_item_uom`](#t_wms_item_uom) | 0 | 136 | 29 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_wms_location`](#t_wms_location) | 0 | 0 | 38 | Y | COA, IQC, Improve, Inventory | 6 |
| [`t_wms_owner`](#t_wms_owner) | 1 | 288 | 25 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_wms_owner_user`](#t_wms_owner_user) | 280 | 200 | 7 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_wms_pick_area`](#t_wms_pick_area) | 0 | 0 | 11 | Y | - | 1 |
| [`t_wms_reason`](#t_wms_reason) | 6 | 216 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_wms_rule`](#t_wms_rule) | 280 | 336 | 14 | Y | COA, IQC, Improve, Inventory | 9 |
| [`t_wms_running_bulk_receive`](#t_wms_running_bulk_receive) | 15 | 72 | 7 | Y | - | 1 |
| [`t_wms_running_inbound_order`](#t_wms_running_inbound_order) | 1,242 | 200 | 7 | Y | Inventory | 1 |
| [`t_wms_sub_category`](#t_wms_sub_category) | 0 | 0 | 10 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_wms_supplier`](#t_wms_supplier) | 214 | 280 | 35 | Y | COA, IQC, Improve, Inventory | 8 |
| [`t_wms_wh`](#t_wms_wh) | 11 | 288 | 33 | Y | COA, IQC, Improve, Inventory | 17 |
| [`t_wms_wh_item`](#t_wms_wh_item) | 947 | 664 | 10 | Y | COA, IQC, Improve, Inventory | 9 |
| [`t_wms_wh_item_line`](#t_wms_wh_item_line) | 74 | 216 | 7 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_wms_wh_item_packing_machine`](#t_wms_wh_item_packing_machine) | 807 | 200 | 7 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_wms_wh_user`](#t_wms_wh_user) | 453 | 1,000 | 9 | Y | COA, IQC, Improve, Inventory | 5 |

#### NC - Non-conformance

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_nc_approval_route`](#t_nc_approval_route) | 1 | 72 | 10 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_nc_approval_route_level`](#t_nc_approval_route_level) | 13 | 72 | 31 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_nc_approval_route_level_condition`](#t_nc_approval_route_level_condition) | 126 | 200 | 29 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_nc_approval_route_level_detail`](#t_nc_approval_route_level_detail) | 17 | 72 | 15 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_nc_building`](#t_nc_building) | 13 | 72 | 8 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_nc_com_combobox_item`](#t_nc_com_combobox_item) | 130 | 200 | 12 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_nc_condition`](#t_nc_condition) | 8 | 72 | 11 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_nc_document`](#t_nc_document) | 212 | 200 | 22 | Y | COA, IQC, Improve, Inventory | 7 |
| [`t_nc_document_apporve`](#t_nc_document_apporve) | 212 | 9,232 | 25 | Y | COA, IQC, Improve, Inventory | 3 |
| [`t_nc_document_apporve_detail`](#t_nc_document_apporve_detail) | 4,250 | 48,976 | 25 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_nc_document_import_file`](#t_nc_document_import_file) | 945 | 584 | 13 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_nc_document_item`](#t_nc_document_item) | 405 | 1,296 | 53 | Y | COA, IQC, Improve, Inventory | 10 |
| [`t_nc_document_item_judgement`](#t_nc_document_item_judgement) | 383 | 328 | 16 | Y | COA, IQC, Improve, Inventory | 8 |
| [`t_nc_document_item_judgement_building`](#t_nc_document_item_judgement_building) | 331 | 136 | 15 | Y | COA, IQC, Improve, Inventory | 6 |
| [`t_nc_document_item_judgement_building_approve`](#t_nc_document_item_judgement_building_approve) | 631 | 3,344 | 16 | Y | COA, IQC, Improve, Inventory | 5 |
| [`t_nc_email_sending_repository`](#t_nc_email_sending_repository) | 0 | 0 | 24 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_nc_email_template`](#t_nc_email_template) | 1 | 72 | 24 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_nc_template_format`](#t_nc_template_format) | 1 | 72 | 9 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_nc_trouble`](#t_nc_trouble) | 33 | 72 | 10 | Y | COA, IQC, Improve, Inventory | 6 |
| [`t_nc_uom`](#t_nc_uom) | 8 | 72 | 9 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_nc_user_department`](#t_nc_user_department) | 20 | 208 | 11 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_nc_user_position`](#t_nc_user_position) | 99 | 1,680 | 16 | Y | COA, IQC, Improve, Inventory | 0 |

#### Special Test - Swab/Waste-water lab

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_st_sw_lab_chemical_bod`](#t_st_sw_lab_chemical_bod) | 5 | 72 | 40 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_chemical_cod`](#t_st_sw_lab_chemical_cod) | 5 | 72 | 38 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_chemical_ds`](#t_st_sw_lab_chemical_ds) | 5 | 72 | 21 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_chemical_ntg`](#t_st_sw_lab_chemical_ntg) | 0 | 0 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_chemical_oil`](#t_st_sw_lab_chemical_oil) | 5 | 72 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_chemical_ph`](#t_st_sw_lab_chemical_ph) | 0 | 0 | 13 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_chemical_ss`](#t_st_sw_lab_chemical_ss) | 5 | 72 | 21 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_bacillus`](#t_st_sw_lab_microbio_bacillus) | 36 | 72 | 22 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_clostridium`](#t_st_sw_lab_microbio_clostridium) | 36 | 72 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_clostridium_water`](#t_st_sw_lab_microbio_clostridium_water) | 0 | 0 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_coliform`](#t_st_sw_lab_microbio_coliform) | 36 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_coliform_hand`](#t_st_sw_lab_microbio_coliform_hand) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_coliform_mpn`](#t_st_sw_lab_microbio_coliform_mpn) | 0 | 0 | 14 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_ecoli`](#t_st_sw_lab_microbio_ecoli) | 36 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_ecoli_hand`](#t_st_sw_lab_microbio_ecoli_hand) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_ecoli_mpn`](#t_st_sw_lab_microbio_ecoli_mpn) | 0 | 0 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_mpn_standard`](#t_st_sw_lab_microbio_mpn_standard) | 24 | 72 | 5 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_residue`](#t_st_sw_lab_microbio_residue) | 0 | 0 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_salmonella`](#t_st_sw_lab_microbio_salmonella) | 36 | 72 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_salmonella_hand`](#t_st_sw_lab_microbio_salmonella_hand) | 0 | 0 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_salmonella_water`](#t_st_sw_lab_microbio_salmonella_water) | 0 | 0 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_stap`](#t_st_sw_lab_microbio_stap) | 36 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_stap_hand`](#t_st_sw_lab_microbio_stap_hand) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_stap_nd`](#t_st_sw_lab_microbio_stap_nd) | 0 | 0 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_tpc`](#t_st_sw_lab_microbio_tpc) | 36 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_tpc_air`](#t_st_sw_lab_microbio_tpc_air) | 3 | 72 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_tpc_hand`](#t_st_sw_lab_microbio_tpc_hand) | 0 | 0 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_tpc_water`](#t_st_sw_lab_microbio_tpc_water) | 0 | 0 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_yeast_mold`](#t_st_sw_lab_microbio_yeast_mold) | 36 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_sw_lab_microbio_yeast_mold_air`](#t_st_sw_lab_microbio_yeast_mold_air) | 3 | 72 | 12 | Y | COA, IQC, Improve, Inventory | 0 |

#### Special Test - lab results

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_st_lab_chemical_fat`](#t_st_lab_chemical_fat) | 0 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_chemical_kf`](#t_st_lab_chemical_kf) | 1 | 72 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_chemical_lod`](#t_st_lab_chemical_lod) | 232 | 136 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_chemical_moisture`](#t_st_lab_chemical_moisture) | 0 | 0 | 15 | Y | COA, IQC, Improve | 0 |
| [`t_st_lab_chemical_msg`](#t_st_lab_chemical_msg) | 153 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_chemical_nacl`](#t_st_lab_chemical_nacl) | 128 | 72 | 19 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_chemical_ntg`](#t_st_lab_chemical_ntg) | 0 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_chemical_ph`](#t_st_lab_chemical_ph) | 46 | 72 | 14 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_chemical_tsugar`](#t_st_lab_chemical_tsugar) | 0 | 0 | 21 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_chemical_wa`](#t_st_lab_chemical_wa) | 1 | 72 | 12 | Y | IQC | 0 |
| [`t_st_lab_microbio_bacillus`](#t_st_lab_microbio_bacillus) | 212 | 72 | 20 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_c_perfringens_cfu`](#t_st_lab_microbio_c_perfringens_cfu) | 74 | 72 | 22 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_c_perfringens_nd`](#t_st_lab_microbio_c_perfringens_nd) | 137 | 72 | 14 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_coliform_cfu`](#t_st_lab_microbio_coliform_cfu) | 3 | 72 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_coliform_mpn`](#t_st_lab_microbio_coliform_mpn) | 1 | 72 | 14 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_ecoli_cfu`](#t_st_lab_microbio_ecoli_cfu) | 0 | 0 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_ecoli_mpn`](#t_st_lab_microbio_ecoli_mpn) | 212 | 136 | 14 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_mpn_standard`](#t_st_lab_microbio_mpn_standard) | 64 | 72 | 5 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_s_aureus_cfu`](#t_st_lab_microbio_s_aureus_cfu) | 212 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_s_aureus_nd`](#t_st_lab_microbio_s_aureus_nd) | 0 | 72 | 14 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_salmonella`](#t_st_lab_microbio_salmonella) | 218 | 136 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_tpc`](#t_st_lab_microbio_tpc) | 212 | 72 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_microbio_yeast_mold`](#t_st_lab_microbio_yeast_mold) | 213 | 136 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_lab_sensory`](#t_st_lab_sensory) | 154 | 136 | 28 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_st_lab_sensory_color_a`](#t_st_lab_sensory_color_a) | 19 | 72 | 13 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_st_lab_sensory_color_b`](#t_st_lab_sensory_color_b) | 16 | 72 | 13 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_st_lab_sensory_color_l`](#t_st_lab_sensory_color_l) | 19 | 72 | 13 | Y | COA, IQC, Improve, Inventory | 1 |

#### Special Test - request / workflow / master

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_st_analysis_method`](#t_st_analysis_method) | 101 | 72 | 14 | Y | COA, IQC, Improve, Inventory | 7 |
| [`t_st_building`](#t_st_building) | 14 | 72 | 11 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_st_building_user`](#t_st_building_user) | 175 | 72 | 7 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_st_com_combobox_item`](#t_st_com_combobox_item) | 171 | 72 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_item`](#t_st_item) | 1 | 72 | 10 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_manage_method_item`](#t_st_manage_method_item) | 3 | 72 | 18 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_st_qaqc_analysis_test`](#t_st_qaqc_analysis_test) | 2,502 | 1,224 | 36 | Y | COA, IQC, Improve, Inventory | 8 |
| [`t_st_qaqc_analysis_transaction`](#t_st_qaqc_analysis_transaction) | 5,477 | 1,224 | 10 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_qaqc_scan`](#t_st_qaqc_scan) | 776 | 456 | 13 | Y | COA, IQC, Improve, Inventory | 9 |
| [`t_st_request_detail`](#t_st_request_detail) | 168 | 136 | 17 | Y | COA, IQC, Improve, Inventory | 7 |
| [`t_st_request_detail_information`](#t_st_request_detail_information) | 0 | 72 | 9 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_request_detail_objective`](#t_st_request_detail_objective) | 168 | 72 | 6 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_st_request_header`](#t_st_request_header) | 172 | 200 | 26 | Y | COA, IQC, Improve, Inventory | 7 |
| [`t_st_request_method`](#t_st_request_method) | 739 | 328 | 13 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_st_request_sample_item`](#t_st_request_sample_item) | 950 | 392 | 13 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_st_running_item`](#t_st_running_item) | 1 | 72 | 4 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_running_special_test`](#t_st_running_special_test) | 2 | 72 | 7 | Y | - | 1 |
| [`t_st_special_test_receive`](#t_st_special_test_receive) | 882 | 584 | 31 | Y | COA, IQC, Improve, Inventory | 10 |
| [`t_st_transaction`](#t_st_transaction) | 10,562 | 5,256 | 18 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_st_uom`](#t_st_uom) | 4 | 72 | 9 | Y | COA, IQC, Improve, Inventory | 0 |

#### Swab & Waste-water - lab results

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_sw_lab_chemical_bod`](#t_sw_lab_chemical_bod) | 108 | 200 | 40 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_sw_lab_chemical_cod`](#t_sw_lab_chemical_cod) | 254 | 264 | 38 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_sw_lab_chemical_ds`](#t_sw_lab_chemical_ds) | 107 | 200 | 21 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_chemical_ntg`](#t_sw_lab_chemical_ntg) | 109 | 72 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_chemical_oil`](#t_sw_lab_chemical_oil) | 451 | 264 | 17 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_sw_lab_chemical_ph`](#t_sw_lab_chemical_ph) | 451 | 264 | 13 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_chemical_ss`](#t_sw_lab_chemical_ss) | 107 | 200 | 21 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_bacillus`](#t_sw_lab_microbio_bacillus) | 1,497 | 712 | 22 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_clostridium`](#t_sw_lab_microbio_clostridium) | 1,407 | 392 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_clostridium_water`](#t_sw_lab_microbio_clostridium_water) | 481 | 200 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_coliform`](#t_sw_lab_microbio_coliform) | 1,497 | 584 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_coliform_hand`](#t_sw_lab_microbio_coliform_hand) | 508 | 200 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_coliform_mpn`](#t_sw_lab_microbio_coliform_mpn) | 481 | 200 | 14 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_ecoli`](#t_sw_lab_microbio_ecoli) | 1,497 | 520 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_ecoli_hand`](#t_sw_lab_microbio_ecoli_hand) | 508 | 200 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_ecoli_mpn`](#t_sw_lab_microbio_ecoli_mpn) | 481 | 200 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_mpn_standard`](#t_sw_lab_microbio_mpn_standard) | 24 | 72 | 5 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_residue`](#t_sw_lab_microbio_residue) | 481 | 200 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_salmonella`](#t_sw_lab_microbio_salmonella) | 1,407 | 456 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_salmonella_hand`](#t_sw_lab_microbio_salmonella_hand) | 508 | 200 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_salmonella_water`](#t_sw_lab_microbio_salmonella_water) | 481 | 200 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_stap`](#t_sw_lab_microbio_stap) | 1,407 | 520 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_stap_hand`](#t_sw_lab_microbio_stap_hand) | 508 | 200 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_stap_nd`](#t_sw_lab_microbio_stap_nd) | 481 | 200 | 11 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_tpc`](#t_sw_lab_microbio_tpc) | 1,497 | 520 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_tpc_air`](#t_sw_lab_microbio_tpc_air) | 2,317 | 712 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_tpc_hand`](#t_sw_lab_microbio_tpc_hand) | 508 | 200 | 17 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_tpc_water`](#t_sw_lab_microbio_tpc_water) | 482 | 200 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_yeast_mold`](#t_sw_lab_microbio_yeast_mold) | 676 | 328 | 16 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_lab_microbio_yeast_mold_air`](#t_sw_lab_microbio_yeast_mold_air) | 2,317 | 648 | 12 | Y | COA, IQC, Improve, Inventory | 0 |

#### Swab & Waste-water - workflow / master

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_sw_analysis_method`](#t_sw_analysis_method) | 29 | 72 | 12 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_sw_building`](#t_sw_building) | 10 | 72 | 11 | Y | COA, IQC, Improve, Inventory | 2 |
| [`t_sw_building_item`](#t_sw_building_item) | 291 | 200 | 8 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_sw_building_user`](#t_sw_building_user) | 305 | 200 | 7 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_sw_com_combobox_item`](#t_sw_com_combobox_item) | 101 | 200 | 12 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_item`](#t_sw_item) | 283 | 136 | 17 | Y | COA, IQC, Improve, Inventory | 8 |
| [`t_sw_item_subname`](#t_sw_item_subname) | 30 | 72 | 10 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_manage_method_item`](#t_sw_manage_method_item) | 1,250 | 456 | 21 | Y | COA, IQC, Improve, Inventory | 5 |
| [`t_sw_product_group`](#t_sw_product_group) | 16 | 72 | 9 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_sw_qaqc_analysis_transaction`](#t_sw_qaqc_analysis_transaction) | 47,217 | 9,800 | 10 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_running_item`](#t_sw_running_item) | 1 | 72 | 4 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_running_swab_plan`](#t_sw_running_swab_plan) | 316 | 72 | 7 | Y | - | 1 |
| [`t_sw_running_waste_water_receive`](#t_sw_running_waste_water_receive) | 370 | 72 | 7 | Y | - | 1 |
| [`t_sw_swab_plan_detail`](#t_sw_swab_plan_detail) | 955 | 200 | 7 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_swab_plan_header`](#t_sw_swab_plan_header) | 954 | 328 | 13 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_swab_plan_item`](#t_sw_swab_plan_item) | 5,622 | 840 | 6 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_swab_qaqc_analysis_test`](#t_sw_swab_qaqc_analysis_test) | 21,923 | 9,416 | 29 | Y | COA, IQC, Improve, Inventory | 5 |
| [`t_sw_swab_qaqc_scan`](#t_sw_swab_qaqc_scan) | 4,945 | 1,864 | 23 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_sw_swab_receive`](#t_sw_swab_receive) | 5,652 | 2,504 | 24 | Y | COA, IQC, Improve, Inventory | 5 |
| [`t_sw_transaction`](#t_sw_transaction) | 75,068 | 23,048 | 15 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_uom`](#t_sw_uom) | 0 | 0 | 9 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_sw_waste_water_qaqc_analysis_test`](#t_sw_waste_water_qaqc_analysis_test) | 1,592 | 712 | 29 | Y | COA, IQC, Improve, Inventory | 5 |
| [`t_sw_waste_water_qaqc_scan`](#t_sw_waste_water_qaqc_scan) | 451 | 200 | 17 | Y | COA, IQC, Improve, Inventory | 4 |
| [`t_sw_waste_water_receive`](#t_sw_waste_water_receive) | 451 | 264 | 21 | Y | COA, IQC, Improve, Inventory | 5 |
| [`t_sw_waste_water_sampling_plan`](#t_sw_waste_water_sampling_plan) | 155 | 72 | 5 | Y | COA, IQC, Improve, Inventory | 0 |

#### Temp / legacy / other

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`API_Para`](#api_para) | 102 | 200 | 2 | Y | - | 0 |
| [`RM_master`](#rm_master) | 981 | 392 | 30 | **N** | - | 0 |
| [`__EFMigrationsHistory`](#__efmigrationshistory) | 0 | 0 | 2 | Y | - | 0 |
| [`_tmpAna`](#_tmpana) | 20 | 72 | 9 | **N** | - | 0 |
| [`_tmpMachineData`](#_tmpmachinedata) | 23 | 72 | 6 | **N** | - | 0 |
| [`bulkmethod`](#bulkmethod) | 430 | 264 | 23 | **N** | - | 0 |
| [`item_amway`](#item_amway) | 17 | 72 | 49 | **N** | - | 0 |
| [`item_uom`](#item_uom) | 19 | 1,544 | 27 | **N** | COA, IQC, Improve, Inventory | 0 |
| [`sysdiagrams`](#sysdiagrams) | 0 | 0 | 5 | Y | - | 8 |
| [`tResourceDT`](#tresourcedt) | 24 | 216 | 7 | **N** | - | 0 |
| [`tResourceMS`](#tresourcems) | 12 | 216 | 10 | **N** | - | 0 |
| [`tempCOA_SPEC`](#tempcoa_spec) | 457 | 136 | 13 | **N** | - | 0 |
| [`tempFixUnit`](#tempfixunit) | 420 | 72 | 2 | **N** | - | 0 |
| [`temp_approve`](#temp_approve) | 13 | 208 | 25 | **N** | - | 0 |

#### WMS host interface

| Table | Rows | Size KB | Cols | PK | Code usage | DB refs |
|---|---:|---:|---:|:-:|---|---:|
| [`t_host_wms_carrier`](#t_host_wms_carrier) | 0 | 0 | 25 | Y | - | 0 |
| [`t_host_wms_customer`](#t_host_wms_customer) | 0 | 0 | 37 | Y | - | 0 |
| [`t_host_wms_customer_ship_to`](#t_host_wms_customer_ship_to) | 0 | 0 | 38 | Y | - | 0 |
| [`t_host_wms_inbound_lpn_detail`](#t_host_wms_inbound_lpn_detail) | 0 | 0 | 46 | Y | - | 0 |
| [`t_host_wms_inbound_order`](#t_host_wms_inbound_order) | 0 | 0 | 29 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_host_wms_inbound_order_comment`](#t_host_wms_inbound_order_comment) | 0 | 0 | 13 | Y | - | 0 |
| [`t_host_wms_inbound_order_detail`](#t_host_wms_inbound_order_detail) | 0 | 0 | 40 | Y | COA, IQC, Improve, Inventory | 0 |
| [`t_host_wms_interface_detail`](#t_host_wms_interface_detail) | 0 | 0 | 40 | Y | - | 0 |
| [`t_host_wms_interface_header`](#t_host_wms_interface_header) | 0 | 0 | 18 | Y | - | 0 |
| [`t_host_wms_item_bom`](#t_host_wms_item_bom) | 0 | 0 | 15 | Y | - | 0 |
| [`t_host_wms_item_bom_detail`](#t_host_wms_item_bom_detail) | 0 | 0 | 15 | Y | - | 0 |
| [`t_host_wms_item_crossref`](#t_host_wms_item_crossref) | 0 | 0 | 13 | Y | - | 0 |
| [`t_host_wms_item_master`](#t_host_wms_item_master) | 460 | 464 | 51 | Y | - | 0 |
| [`t_host_wms_item_uom`](#t_host_wms_item_uom) | 0 | 0 | 28 | Y | - | 0 |
| [`t_host_wms_location`](#t_host_wms_location) | 0 | 0 | 36 | Y | - | 0 |
| [`t_host_wms_purchase`](#t_host_wms_purchase) | 0 | 0 | 14 | Y | - | 0 |
| [`t_host_wms_receipt_conf_detail_export`](#t_host_wms_receipt_conf_detail_export) | 33 | 200 | 41 | Y | COA, IQC, Improve, Inventory | 3 |
| [`t_host_wms_receipt_conf_header_export`](#t_host_wms_receipt_conf_header_export) | 31 | 200 | 29 | Y | COA, IQC, Improve, Inventory | 3 |
| [`t_host_wms_receipt_export`](#t_host_wms_receipt_export) | 0 | 0 | 24 | Y | - | 1 |
| [`t_host_wms_ship_conf_detail_export`](#t_host_wms_ship_conf_detail_export) | 0 | 0 | 42 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_host_wms_ship_conf_header_export`](#t_host_wms_ship_conf_header_export) | 0 | 0 | 58 | Y | COA, IQC, Improve, Inventory | 1 |
| [`t_host_wms_supplier`](#t_host_wms_supplier) | 0 | 0 | 37 | Y | - | 0 |
| [`t_host_wms_trans_export`](#t_host_wms_trans_export) | 14 | 208 | 71 | Y | - | 1 |
| [`t_host_wms_trans_import`](#t_host_wms_trans_import) | 0 | 0 | 69 | Y | - | 0 |
| [`t_host_wms_transfer_order`](#t_host_wms_transfer_order) | 0 | 0 | 24 | Y | - | 0 |
| [`t_host_wms_transfer_order_detail`](#t_host_wms_transfer_order_detail) | 0 | 0 | 21 | Y | - | 0 |
| [`t_host_wms_update_expiration`](#t_host_wms_update_expiration) | 0 | 0 | 20 | Y | - | 0 |
| [`t_host_wms_update_invoice`](#t_host_wms_update_invoice) | 0 | 0 | 12 | Y | - | 0 |

## 3. Table details

### Module: Common framework

<a id="t_com_adjustment_running"></a>
#### t_com_adjustment_running

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:45:16 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | year | varchar(4) | Y |  |  |
| 3 | running | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_adjust_running | CLUSTERED | PK | id |  | 0/0/0/0 |

<a id="t_com_api_control_screen"></a>
#### t_com_api_control_screen

Rows: **475** · Size: 200 KB · Created: 2020-02-25 22:17:25 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | control_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | function_id | varchar(50) | N |  |  |
| 3 | control_name | varchar(50) | N |  |  |
| 4 | control_type | varchar(50) | N |  |  |
| 5 | control_text | varchar(50) | Y |  |  |
| 6 | message_default | nvarchar(150) | Y |  |  |
| 7 | data_field | varchar(50) | Y |  |  |
| 8 | control_length | int | Y |  |  |
| 9 | control_sequence | int | N |  | DEFAULT ((1)) |
| 10 | control_sequence_sub | int | Y |  | DEFAULT ((0)) |
| 11 | is_display | bit | N |  | DEFAULT ((1)) |
| 12 | is_color | bit | N |  |  |
| 13 | is_validate_value | bit | N |  |  |
| 14 | is_active | bit | N |  | DEFAULT ((1)) |
| 15 | is_api_prev | bit | N |  |  |
| 16 | is_api_curr | bit | N |  |  |
| 17 | is_api_next | bit | N |  |  |
| 18 | is_focus | bit | N |  | DEFAULT ((1)) |
| 19 | is_readonly | bit | N |  | DEFAULT ((0)) |
| 20 | data_src_api_params | varchar(100) | Y |  |  |
| 21 | data_src_field_display | varchar(50) | Y |  |  |
| 22 | data_src_field_value | varchar(50) | Y |  |  |
| 23 | create_by | nvarchar(25) | N |  | DEFAULT (N'admin'); User ID of the person that create the record. |
| 24 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 25 | update_by | nvarchar(25) | Y |  |  |
| 26 | update_date | datetime | Y |  |  |
| 27 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_api_control_screen | CLUSTERED | PK | control_id |  | 0/0/0/0 |

<a id="t_com_api_control_screen_opt"></a>
#### t_com_api_control_screen_opt

Rows: **34** · Size: 72 KB · Created: 2021-01-15 17:19:22 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | option_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | control_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 3 | function_id | varchar(50) | N |  |  |
| 4 | option_name | nvarchar(50) | N |  |  |
| 5 | api_url | varchar(200) | Y |  |  |
| 6 | is_active | bit | N |  | DEFAULT ((1)) |
| 7 | is_confirm | bit | N |  |  |
| 9 | create_by | nvarchar(25) | N |  | DEFAULT (N'admin'); User ID of the person that create the record. |
| 10 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 11 | update_by | nvarchar(25) | Y |  |  |
| 12 | update_date | datetime | Y |  |  |
| 13 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 14 | store_procedure | nvarchar(100) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_api_control_screen_opt | CLUSTERED | PK | option_id |  | 0/0/0/0 |

<a id="t_com_api_control_type"></a>
#### t_com_api_control_type

Rows: **8** · Size: 72 KB · Created: 2019-11-27 17:45:27 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | control_type | varchar(50) | N | PK |  |
| 2 | control_type_name | varchar(100) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_api_controls | CLUSTERED | PK | control_type |  | 0/0/0/0 |

<a id="t_com_api_function"></a>
#### t_com_api_function

Rows: **19** · Size: 72 KB · Created: 2020-03-03 22:29:24 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | function_id | varchar(50) | N | PK |  |
| 2 | api_url_init | nvarchar(200) | Y |  |  |
| 3 | api_url_prev | nvarchar(200) | Y |  |  |
| 4 | api_url_curr | nvarchar(200) | Y |  |  |
| 5 | api_url_next | nvarchar(200) | Y |  |  |
| 6 | api_url_next_2d | nvarchar(200) | Y |  |  |
| 7 | api_url_datasource | nvarchar(200) | Y |  |  |
| 8 | api_url_barcode_fm | nvarchar(200) | Y |  |  |
| 9 | is_auto_save_2d | bit | N |  | DEFAULT ((0)) |
| 10 | create_by | nvarchar(25) | N |  | DEFAULT (N'admin'); User ID of the person that create the record. |
| 11 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 12 | update_by | nvarchar(25) | Y |  |  |
| 13 | update_date | datetime | Y |  |  |
| 14 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_api_function | CLUSTERED | PK | function_id |  | 0/1/0/0 |

<a id="t_com_api_mapping_parameter"></a>
#### t_com_api_mapping_parameter

Rows: **1,561** · Size: 264 KB · Created: 2019-11-27 17:46:17 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | mapping_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | parameter_name | varchar(100) | Y |  |  |
| 3 | data_field | varchar(100) | Y |  |  |
| 4 | stored_procedure_name | varchar(200) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_api_mapping_parameter | CLUSTERED | PK | mapping_id |  | 0/0/0/0 |

<a id="t_com_barcode_format"></a>
#### t_com_barcode_format

Rows: **18** · Size: 72 KB · Created: 2020-05-12 15:56:27 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tag_id | uniqueidentifier | N | PK |  |
| 2 | tag_function | varchar(80) | Y |  |  |
| 3 | tag_name | varchar(50) | Y |  |  |
| 4 | tag_sequence | int | N |  |  |
| 5 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 6 | create_by | nvarchar(25) | N |  |  |
| 7 | create_date | datetime | N |  |  |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_barcood_format | CLUSTERED | PK | tag_id |  | 0/0/0/0 |

<a id="t_com_combobox_item"></a>
#### t_com_combobox_item

Rows: **534** · Size: 200 KB · Created: 2024-11-19 14:04:24 · Modified: 2024-11-19 14:04:25

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | combobox_item_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | group_name | varchar(50) | N |  |  |
| 3 | value_member | varchar(50) | N |  |  |
| 4 | display_member | nvarchar(50) | N |  |  |
| 5 | description | nvarchar(255) | Y |  |  |
| 6 | display_sequence | int | Y |  |  |
| 7 | is_active | nvarchar(3) | Y |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 8 | create_by | nvarchar(25) | N |  |  |
| 9 | create_datetime | datetime | N |  | DEFAULT (getdate()) |
| 10 | update_by | nvarchar(25) | Y |  |  |
| 11 | update_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | N |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_combobox_item | CLUSTERED | PK | combobox_item_id |  | 99/2812/0/44 |

Referenced by: `t_wms_wh_item_line`(combobox_item_id)

<a id="t_com_config_barcode_service"></a>
#### t_com_config_barcode_service

Rows: **1** · Size: 72 KB · Created: 2020-08-19 10:08:26 · Modified: 2020-08-19 10:08:26 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | barcode_service_id | uniqueidentifier | N |  | DEFAULT (newid()); idel,processing |
| 2 | barcode_service_name | nvarchar(255) | N |  |  |
| 3 | barcode_service_url | nvarchar(255) | N |  |  |
| 4 | is_active | varchar(3) | N |  | DEFAULT ('YES') |
| 5 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 6 | create_by | nvarchar(25) | N |  |  |

<a id="t_com_config_printer"></a>
#### t_com_config_printer

Rows: **1** · Size: 72 KB · Created: 2019-11-29 01:49:01 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | printer_id | uniqueidentifier | N | PK | DEFAULT ('idel'); idel,processing |
| 2 | printer_name | nvarchar(255) | N |  |  |
| 3 | printer_desc | nvarchar(255) | Y |  |  |
| 4 | is_active | varchar(3) | N |  | DEFAULT ('YES') |
| 5 | create_date | datetime | N |  |  |
| 6 | create_by | nvarchar(25) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_config_printer | CLUSTERED | PK | printer_id |  | 1/1/0/0 |

Referenced by: `t_com_config_printer_group_mapping`(printer_id)

<a id="t_com_config_printer_group"></a>
#### t_com_config_printer_group

Rows: **0** · Size: 0 KB · Created: 2020-06-10 10:47:32 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | group_id | uniqueidentifier | N | PK |  |
| 2 | group_name | nvarchar(50) | N |  |  |
| 3 | group_desc | nvarchar(255) | Y |  |  |
| 4 | group_type | nvarchar(50) | N |  |  |
| 5 | wh_master_id | uniqueidentifier | Y | FK→t_wms_wh.wh_master_id |  |
| 6 | location_id | varchar(40) | Y |  |  |
| 7 | is_active | varchar(3) | N |  |  |
| 8 | create_date | datetime | N |  |  |
| 9 | create_by | nvarchar(25) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_config_printing | CLUSTERED | PK | group_id |  | 1/1/0/0 |

Referenced by: `t_com_config_printer_group_mapping`(group_id)

<a id="t_com_config_printer_group_mapping"></a>
#### t_com_config_printer_group_mapping

Rows: **0** · Size: 0 KB · Created: 2019-11-29 01:50:59 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | group_printer_id | uniqueidentifier | N | PK |  |
| 2 | group_id | uniqueidentifier | N | FK→t_com_config_printer_group.group_id |  |
| 3 | printer_id | uniqueidentifier | N | FK→t_com_config_printer.printer_id |  |
| 4 | sequence | int | N |  |  |
| 5 | bartender_exe_filepath | nvarchar(255) | Y |  |  |
| 6 | bartender_btw_filepath | nvarchar(255) | Y |  |  |
| 7 | bartender_argument_command | nvarchar(255) | Y |  |  |
| 8 | bartender_data_filepath | nvarchar(255) | N |  |  |
| 9 | bartender_trigger_filepath | nvarchar(255) | N |  |  |
| 10 | is_active | varchar(3) | N |  |  |
| 11 | create_date | datetime | N |  |  |
| 12 | create_by | nvarchar(25) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_config_printer_group_mapping | CLUSTERED | PK | group_printer_id |  | 0/1/0/0 |

<a id="t_com_config_printer_server"></a>
#### t_com_config_printer_server

Rows: **1** · Size: 16 KB · Created: 2019-11-27 17:46:00 · Modified: 2019-11-27 17:46:00 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | server_id | uniqueidentifier | N |  |  |
| 2 | server_name | nvarchar(50) | N |  |  |
| 3 | server_desc | nvarchar(255) | Y |  |  |
| 4 | dir_share_path | nvarchar(255) | N |  |  |
| 5 | username | nvarchar(50) | N |  |  |
| 6 | password | nvarchar(50) | N |  |  |
| 7 | is_active | varchar(3) | N |  |  |
| 8 | create_date | datetime | N |  |  |
| 9 | create_by | nvarchar(25) | N |  |  |

<a id="t_com_controls"></a>
#### t_com_controls

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:57:14 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | control_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | funtion_id | varchar(40) | Y |  |  |
| 3 | control_name | varchar(50) | Y |  |  |
| 4 | control_caption1 | varchar(50) | Y |  |  |
| 5 | control_caption2 | varchar(50) | Y |  |  |
| 6 | control_caption3 | varchar(50) | Y |  |  |
| 7 | control_type | varchar(40) | Y |  |  |
| 8 | control_message | nvarchar(150) | Y |  |  |
| 9 | control_sequence | int | N |  |  |
| 10 | control_mexLength | int | N |  |  |
| 11 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 12 | create_by | nvarchar(25) | N |  |  |
| 13 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 14 | update_by | nvarchar(25) | Y |  |  |
| 15 | update_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_controls | CLUSTERED | PK | control_id |  | 0/0/0/0 |

<a id="t_com_interface"></a>
#### t_com_interface

Rows: **1** · Size: 72 KB · Created: 2022-07-19 15:41:49 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | interface_time_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | interface_type | varchar(50) | N |  |  |
| 3 | last_interface_time | datetime | N |  |  |
| 4 | interface_status | varchar(10) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_interface | CLUSTERED | PK | interface_time_id |  | 0/0/0/0 |

<a id="t_com_interface_running"></a>
#### t_com_interface_running

Rows: **15** · Size: 72 KB · Created: 2019-11-27 17:48:31 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | working_date | varchar(8) | Y |  |  |
| 2 | last_running | int | Y |  |  |
| 3 | record_id | uniqueidentifier | N | PK | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_interface_running | CLUSTERED | PK | record_id |  | 0/0/0/0 |

<a id="t_com_locale"></a>
#### t_com_locale

Rows: **2** · Size: 216 KB · Created: 2020-05-12 15:52:48 · Modified: 2024-10-29 11:27:48 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | locale_id | varchar(40) | N | PK | DEFAULT (newid()); Locale identifier (GUID) |
| 2 | name | nvarchar(50) | N |  | Locale name |
| 3 | description | nvarchar(100) | Y |  | DEFAULT (N'Long description'); Long description |
| 4 | locale | varchar(40) | N |  | Global locale code. Such as 1033 equals the English (United States) locale. |
| 5 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are: YES : Active NO : InActive |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date the record was created |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that created the record |
| 8 | rowversion | timestamp | N |  | Last system timestamp after change the record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_com_locale | NONCLUSTERED | PK | locale_id |  | 0/0/0/0 |
| IX_t_com_locale | NONCLUSTERED | UQ | locale_id |  | 0/0/0/0 |

Referenced by: `t_com_resource_detail`(locale_id)

<a id="t_com_location_color_setup"></a>
#### t_com_location_color_setup

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:58:55 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | loc_color_id | uniqueidentifier | N | PK |  |
| 2 | loc_color_description | nvarchar(100) | N |  |  |
| 3 | min_value | float | N |  |  |
| 4 | max_value | float | N |  |  |
| 5 | hex_code | nvarchar(30) | N |  |  |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 7 | create_by | nvarchar(25) | N |  |  |
| 8 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_location_color_setup | CLUSTERED | PK | loc_color_id |  | 0/0/0/0 |

<a id="t_com_location_size"></a>
#### t_com_location_size

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:58:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | loc_inforvis_id | uniqueidentifier | N | PK |  |
| 2 | x_max | int | N |  |  |
| 3 | y_max | int | N |  |  |
| 4 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 5 | create_by | nvarchar(25) | N |  |  |
| 6 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_location_size | CLUSTERED | PK | loc_inforvis_id |  | 0/0/0/0 |

<a id="t_com_manu_to_function"></a>
#### t_com_manu_to_function

Rows: **25** · Size: 72 KB · Created: 2019-11-27 17:47:56 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | manu_to_function_id | uniqueidentifier | N | PK |  |
| 2 | process_form | varchar(100) | Y |  |  |
| 3 | funtion_id | varchar(100) | Y |  |  |
| 4 | tag_function | varchar(80) | Y |  |  |
| 5 | is_active | varchar(3) | N |  | DEFAULT ((1)) |
| 6 | create_by | nvarchar(25) | N |  | DEFAULT (N'admin'); User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_manu_to_function | CLUSTERED | PK | manu_to_function_id |  | 0/0/0/0 |

<a id="t_com_print_barcode"></a>
#### t_com_print_barcode

Rows: **4** · Size: 72 KB · Created: 2019-11-27 17:47:52 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_master_id | uniqueidentifier | N |  |  |
| 3 | running_value | int | N |  |  |
| 4 | prefix | nvarchar(10) | Y |  |  |
| 5 | suffix | nvarchar(10) | Y |  |  |
| 6 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_print_barcode | CLUSTERED | PK | running_id |  | 0/0/0/0 |

<a id="t_com_print_barcode_serial"></a>
#### t_com_print_barcode_serial

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:47:48 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | running_value | int | N |  |  |
| 3 | prefix | nvarchar(10) | Y |  |  |
| 4 | suffix | nvarchar(10) | Y |  |  |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_print_barcode_serial | CLUSTERED | PK | running_id |  | 0/0/0/0 |

<a id="t_com_process_log"></a>
#### t_com_process_log

Rows: **124** · Size: 336 KB · Created: 2020-05-12 15:58:00 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | process_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | app_id | varchar(40) | N |  |  |
| 3 | log_type | nvarchar(50) | N |  |  |
| 4 | warehouse | nvarchar(25) | N |  |  |
| 5 | device | nvarchar(50) | N |  |  |
| 6 | process | nvarchar(50) | N |  |  |
| 7 | process_datetime | datetime | N |  | DEFAULT (getdate()) |
| 8 | data_1 | nvarchar(1000) | N |  |  |
| 9 | data_2 | nvarchar(1000) | Y |  |  |
| 10 | data_3 | nvarchar(1000) | Y |  |  |
| 11 | data_4 | nvarchar(1000) | Y |  |  |
| 12 | message | nvarchar(100) | N |  |  |
| 13 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 14 | create_by | nvarchar(25) | N |  |  |
| 15 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_com_process_log | NONCLUSTERED | PK | process_id |  | 0/0/0/0 |

<a id="t_com_process_screen_log"></a>
#### t_com_process_screen_log

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:47:18 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | process_log_id | uniqueidentifier | N | PK |  |
| 2 | function_id | varchar(50) | N |  |  |
| 3 | control_name | varchar(50) | N |  |  |
| 4 | wh_id | nvarchar(25) | Y |  |  |
| 5 | order_number | nvarchar(50) | Y |  |  |
| 6 | location | nvarchar(50) | Y |  |  |
| 7 | parent_lpn | nvarchar(25) | Y |  |  |
| 8 | lpn | nvarchar(25) | Y |  |  |
| 9 | item_number | nvarchar(50) | Y |  |  |
| 10 | lot_number | nvarchar(50) | Y |  |  |
| 11 | expiry_date | nvarchar(50) | Y |  |  |
| 12 | attribute1 | nvarchar(100) | Y |  |  |
| 13 | attribute2 | nvarchar(100) | Y |  |  |
| 14 | attribute3 | nvarchar(100) | Y |  |  |
| 15 | attribute4 | nvarchar(100) | Y |  |  |
| 16 | attribute5 | nvarchar(100) | Y |  |  |
| 17 | serial_number | nvarchar(50) | Y |  |  |
| 18 | inv_status | nvarchar(50) | Y |  |  |
| 19 | error_code | nvarchar(50) | Y |  |  |
| 20 | error_message | nvarchar(500) | Y |  |  |
| 21 | data_1 | nvarchar(1000) | Y |  |  |
| 22 | data_2 | nvarchar(1000) | Y |  |  |
| 23 | data_3 | nvarchar(1000) | Y |  |  |
| 24 | data_4 | nvarchar(1000) | Y |  |  |
| 25 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 26 | create_by | nvarchar(50) | N |  |  |
| 27 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_process_screen_log | CLUSTERED | PK | process_log_id |  | 0/2/0/0 |

<a id="t_com_reference_running"></a>
#### t_com_reference_running

Rows: **21** · Size: 72 KB · Created: 2019-11-27 17:47:11 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | record_id | uniqueidentifier | N | PK |  |
| 2 | working_date | varchar(8) | N |  |  |
| 3 | last_running | int | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_referance_running | CLUSTERED | PK | record_id |  | 0/0/0/0 |

<a id="t_com_report_manager"></a>
#### t_com_report_manager

Rows: **89** · Size: 144 KB · Created: 2020-05-12 15:58:24 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | report_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | app_id | varchar(40) | N |  |  |
| 3 | form_name | nvarchar(100) | N |  |  |
| 4 | report_name | nvarchar(100) | N |  |  |
| 5 | report_seq | nvarchar(10) | Y |  |  |
| 6 | report_file_name | nvarchar(100) | N |  |  |
| 7 | report_type | nvarchar(100) | N |  |  |
| 8 | is_active | nvarchar(3) | N |  |  |
| 9 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 10 | create_by | nvarchar(25) | N |  |  |
| 11 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_com_report_manager | NONCLUSTERED | PK | report_id |  | 48/1/0/1 |

Referenced by: `t_com_report_mapping_para`(report_id)

<a id="t_com_report_mapping_para"></a>
#### t_com_report_mapping_para

Rows: **2** · Size: 144 KB · Created: 2020-05-12 15:58:32 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | para_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | report_id | uniqueidentifier | N | FK→t_com_report_manager.report_id |  |
| 3 | report_para_name | nvarchar(50) | N |  |  |
| 4 | program_para_name | nvarchar(50) | N |  |  |
| 5 | is_active | varchar(3) | N |  |  |
| 6 | create_date | datetime | N |  |  |
| 7 | create_by | nvarchar(25) | N |  |  |
| 8 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_com_report_mapping_para | NONCLUSTERED | PK | para_id |  | 0/0/0/1 |

<a id="t_com_resource_detail"></a>
#### t_com_resource_detail

Rows: **4,021** · Size: 904 KB · Created: 2020-05-12 15:49:41 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | resource_detail_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | resource_master_id | varchar(40) | N | FK→t_com_resource_master.resource_master_id |  |
| 3 | locale_id | varchar(40) | N | FK→t_com_locale.locale_id |  |
| 4 | value | nvarchar(max) | N |  |  |
| 5 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 6 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM') |
| 7 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_resource_detail_1 | CLUSTERED | PK | resource_detail_id |  | 0/4655/0/0 |

<a id="t_com_resource_master"></a>
#### t_com_resource_master

Rows: **3,418** · Size: 1,296 KB · Created: 2020-05-12 15:49:26 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | resource_master_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | app_id | varchar(40) | N |  |  |
| 3 | resource_group | nvarchar(50) | Y |  |  |
| 4 | resource_form_id | nvarchar(50) | Y |  |  |
| 5 | resource_name | nvarchar(50) | N |  |  |
| 6 | description | nvarchar(100) | Y |  |  |
| 7 | default_value | nvarchar(max) | N |  |  |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 9 | create_by | nvarchar(50) | N |  | DEFAULT ('SYSTEM') |
| 10 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_com_resource_master | NONCLUSTERED | PK | resource_master_id |  | 0/1/0/3 |

Referenced by: `t_com_resource_detail`(resource_master_id)

<a id="t_com_serial_running"></a>
#### t_com_serial_running

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:49:15 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_serial_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | prefix | nvarchar(10) | Y |  |  |
| 3 | running_code | nvarchar(6) | N |  | Running Format yyMMddxxxx |
| 4 | running_value | int | N |  |  |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_serial_running | CLUSTERED | PK | running_serial_id |  | 0/0/0/0 |

<a id="t_com_style_device"></a>
#### t_com_style_device

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:55:39 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | style_id | uniqueidentifier | N | PK |  |
| 2 | style_solution | varchar(40) | N |  |  |
| 3 | style_form_base | varchar(40) | N |  |  |
| 4 | font | varchar(40) | N |  |  |
| 5 | font_size | int | N |  |  |
| 6 | font_manu_size | int | Y |  |  |
| 7 | size_pnl_titel | varchar(10) | N |  |  |
| 8 | size_pnl_body | varchar(10) | N |  |  |
| 9 | size_pnl_msg_box | varchar(10) | N |  |  |
| 10 | location_one_first | varchar(10) | N |  |  |
| 11 | location_two_first | varchar(10) | N |  |  |
| 12 | location_one_second | varchar(10) | Y |  |  |
| 13 | location_two_second | varchar(10) | Y |  |  |
| 14 | location_three_second | varchar(10) | Y |  |  |
| 15 | location_four_second | varchar(10) | Y |  |  |
| 16 | location_one_tertiary | varchar(10) | Y |  |  |
| 17 | location_two_tertiary | varchar(10) | Y |  |  |
| 18 | location_three_tertiary | varchar(10) | Y |  |  |
| 19 | location_four_tertiary | varchar(10) | Y |  |  |
| 20 | location_five_tertiary | varchar(10) | Y |  |  |
| 21 | location_six_tertiary | varchar(10) | Y |  |  |
| 22 | img_size_first | varchar(10) | Y |  |  |
| 23 | img_location_first | varchar(10) | Y |  |  |
| 24 | img_size_second | varchar(10) | Y |  |  |
| 25 | img_location_second | varchar(10) | Y |  |  |
| 26 | user_def1 | varchar(10) | Y |  |  |
| 27 | user_def2 | varchar(10) | Y |  |  |
| 28 | user_def3 | varchar(10) | Y |  |  |
| 29 | user_def4 | varchar(10) | Y |  |  |
| 30 | user_def5 | varchar(10) | Y |  |  |
| 31 | user_def6 | varchar(10) | Y |  |  |
| 32 | user_def7 | varchar(10) | Y |  |  |
| 33 | user_def8 | varchar(10) | Y |  |  |
| 34 | is_active | nvarchar(3) | N |  |  |
| 35 | create_by | nvarchar(25) | N |  |  |
| 36 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 37 | update_by | nvarchar(25) | Y |  |  |
| 38 | update_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_com_style_device | CLUSTERED | PK | style_id |  | 0/0/0/0 |

<a id="t_com_tran_log"></a>
#### t_com_tran_log

Rows: **528** · Size: 2,512 KB · Created: 2019-11-27 17:49:17 · Modified: 2024-10-29 11:27:44 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | app_id | varchar(40) | N |  |  |
| 3 | app_name | nvarchar(100) | Y |  |  |
| 4 | tran_type | nvarchar(20) | N |  |  |
| 5 | sub_tran_type | nvarchar(20) | Y |  |  |
| 6 | description | nvarchar(100) | Y |  |  |
| 7 | start_tran_datetime | datetime | N |  |  |
| 8 | end_tran_datetime | datetime | Y |  |  |
| 9 | warehouse | nvarchar(25) | Y |  |  |
| 10 | to_warehouse | nvarchar(25) | Y |  |  |
| 11 | location | nvarchar(50) | Y |  |  |
| 12 | to_location | nvarchar(50) | Y |  |  |
| 13 | owner | nvarchar(50) | Y |  |  |
| 14 | to_owner | nvarchar(50) | Y |  |  |
| 15 | item_number | nvarchar(50) | Y |  |  |
| 16 | quantity | float | N |  | DEFAULT ((0)) |
| 17 | quantity_uom | nvarchar(40) | Y |  |  |
| 18 | after_quantity | float | Y |  |  |
| 19 | after_quantity_uom | nvarchar(40) | Y |  |  |
| 20 | lot_number | nvarchar(100) | Y |  |  |
| 21 | after_lot_number | nvarchar(100) | Y |  |  |
| 22 | expiry_date | datetime | Y |  |  |
| 23 | after_expiry_date | datetime | Y |  |  |
| 24 | serial_number | nvarchar(100) | Y |  |  |
| 25 | attribute1 | nvarchar(100) | Y |  |  |
| 26 | after_attribute1 | nvarchar(100) | Y |  |  |
| 27 | attribute2 | nvarchar(100) | Y |  |  |
| 28 | after_attribute2 | nvarchar(100) | Y |  |  |
| 29 | attribute3 | nvarchar(100) | Y |  |  |
| 30 | after_attribute3 | nvarchar(100) | Y |  |  |
| 31 | attribute4 | nvarchar(100) | Y |  |  |
| 32 | after_attribute4 | nvarchar(100) | Y |  |  |
| 33 | attribute5 | nvarchar(100) | Y |  |  |
| 34 | after_attribute5 | nvarchar(100) | Y |  |  |
| 35 | user_id | nvarchar(25) | Y |  |  |
| 36 | reference_number | nvarchar(50) | Y |  |  |
| 37 | control_number | nvarchar(50) | Y |  |  |
| 38 | lpn | nvarchar(25) | Y |  |  |
| 39 | after_lpn | nvarchar(25) | Y |  |  |
| 40 | parent_lpn | nvarchar(25) | Y |  |  |
| 41 | after_parent_lpn | nvarchar(25) | Y |  |  |
| 42 | status | nvarchar(15) | Y |  |  |
| 43 | after_status | nvarchar(15) | Y |  |  |
| 44 | zone | nvarchar(50) | Y |  |  |
| 45 | to_zone | nvarchar(50) | Y |  |  |
| 46 | order_number | nvarchar(40) | Y |  |  |
| 47 | line_number | nvarchar(10) | Y |  |  |
| 48 | control_value_1 | nvarchar(100) | Y |  |  |
| 49 | control_value_2 | nvarchar(100) | Y |  |  |
| 50 | reason_code | nvarchar(20) | Y |  |  |
| 51 | udf_1 | nvarchar(2000) | Y |  |  |
| 52 | udf_2 | nvarchar(2000) | Y |  |  |
| 53 | udf_3 | nvarchar(2000) | Y |  |  |
| 54 | udf_4 | nvarchar(2000) | Y |  |  |
| 55 | udf_datetime_1 | datetime | Y |  |  |
| 56 | udf_datetime_2 | datetime | Y |  |  |
| 57 | udf_datetime_3 | datetime | Y |  |  |
| 58 | receive_date | date | Y |  |  |
| 59 | mfg_date | date | Y |  |  |
| 60 | pick_location | nvarchar(50) | Y |  |  |
| 61 | device | nvarchar(50) | Y |  |  |
| 62 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 63 | create_by | nvarchar(25) | N |  |  |
| 64 | rowversion | timestamp | N |  |  |
| 65 | input_quantity | float | Y |  |  |
| 66 | input_uom | nvarchar(40) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_com_tran_log | NONCLUSTERED | PK | tran_id |  | 0/0/0/0 |

<a id="t_com_transaction"></a>
#### t_com_transaction

Rows: **3,290** · Size: 1,168 KB · Created: 2020-05-12 15:59:14 · Modified: 2024-10-29 11:27:47 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | transaction_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | app_id | varchar(40) | N |  | DEFAULT ('app_id') |
| 3 | wh_id | nvarchar(25) | Y |  |  |
| 4 | tran_type | nvarchar(20) | N |  |  |
| 5 | sub_tran_type | nvarchar(20) | Y |  |  |
| 6 | description | nvarchar(100) | Y |  |  |
| 7 | tran_log | nvarchar(50) | N |  | DEFAULT ('YES') |
| 8 | process_log | nvarchar(50) | N |  | DEFAULT ('NO') |
| 9 | win_event_viewer | nvarchar(50) | N |  | DEFAULT ('NO') |
| 10 | host_interface_manager | nvarchar(50) | N |  | DEFAULT ('YES') |
| 11 | interface_immediate | nvarchar(3) | N |  | DEFAULT ('YES') |
| 12 | interface_when_tran | nvarchar(10) | Y |  |  |
| 13 | is_active | nvarchar(3) | N |  |  |
| 14 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 15 | create_by | nvarchar(25) | N |  | DEFAULT ('SYSTEM') |
| 16 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_com_transaction | NONCLUSTERED | PK | transaction_id |  | 0/0/0/0 |

<a id="t_com_web_control_screen"></a>
#### t_com_web_control_screen

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:49:48 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | control_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | function_id | varchar(50) | N |  |  |
| 3 | control_name | varchar(50) | N |  |  |
| 4 | control_type | varchar(50) | N |  |  |
| 5 | control_text | varchar(50) | Y |  |  |
| 6 | message_default | nvarchar(150) | Y |  |  |
| 7 | data_field | varchar(50) | Y |  |  |
| 8 | control_length | int | Y |  |  |
| 9 | control_sequence | int | N |  | DEFAULT ((1)) |
| 10 | control_sequence_sub | int | Y |  | DEFAULT ((0)) |
| 11 | is_display | bit | N |  | DEFAULT ((1)) |
| 12 | is_active | bit | N |  | DEFAULT ((1)) |
| 13 | data_src_api_params | varchar(100) | Y |  |  |
| 14 | data_src_field_display | varchar(50) | Y |  |  |
| 15 | data_src_field_value | varchar(50) | Y |  |  |
| 16 | is_api_prev | bit | N |  |  |
| 17 | is_api_curr | bit | N |  |  |
| 18 | is_api_next | bit | N |  |  |
| 19 | create_by | nvarchar(25) | N |  | DEFAULT (N'admin') |
| 20 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 21 | update_by | nvarchar(25) | Y |  |  |
| 22 | update_date | datetime | Y |  |  |
| 23 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_web_api_control_screen | CLUSTERED | PK | control_id |  | 0/0/0/0 |

<a id="t_com_web_control_screen_opt"></a>
#### t_com_web_control_screen_opt

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:49:45 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | option_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | control_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 3 | function_id | varchar(50) | N |  |  |
| 4 | option_name | nvarchar(50) | N |  |  |
| 5 | api_url | varchar(200) | Y |  |  |
| 6 | is_active | bit | N |  | DEFAULT ((1)) |
| 7 | create_by | nvarchar(25) | N |  | DEFAULT (N'admin') |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  |  |
| 12 | store_procedure | nvarchar(100) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_web_api_control_screen_opt | CLUSTERED | PK | option_id |  | 0/0/0/0 |

<a id="t_com_web_control_type"></a>
#### t_com_web_control_type

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:49:40 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | control_type | varchar(50) | N | PK |  |
| 2 | control_type_name | varchar(100) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_web_api_controls | CLUSTERED | PK | control_type |  | 0/0/0/0 |

<a id="t_com_web_function"></a>
#### t_com_web_function

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:49:36 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | function_id | int | N | PK | IDENTITY |
| 2 | function_name | nvarchar(150) | Y |  |  |
| 3 | create_by | nvarchar(25) | N |  | DEFAULT (N'admin') |
| 4 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 5 | update_by | nvarchar(25) | Y |  |  |
| 6 | update_date | datetime | Y |  |  |
| 7 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_web_api_function | CLUSTERED | PK | function_id |  | 0/0/0/0 |

### Module: IQC - instrument & standard checks

<a id="t_iqc_acceptance_standard"></a>
#### t_iqc_acceptance_standard

Rows: **19** · Size: 72 KB · Created: 2026-02-11 10:09:13 · Modified: 2026-02-11 10:09:21

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | acceptance_criteria_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | iqc_type | nvarchar(20) | Y |  |  |
| 3 | iqc_lab | nvarchar(50) | Y |  |  |
| 4 | test_item_name | nvarchar(50) | Y |  |  |
| 5 | acceptance_value1 | float | Y |  |  |
| 6 | acceptance_value2 | float | Y |  |  |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_acceptance_standard | CLUSTERED | PK | acceptance_criteria_id |  | 0/192/0/0 |

<a id="t_iqc_duplicate_test"></a>
#### t_iqc_duplicate_test

Rows: **31** · Size: 72 KB · Created: 2025-12-08 15:30:19 · Modified: 2026-01-21 10:58:52

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | duplicate_test_data_id | uniqueidentifier | N | PK |  |
| 2 | analysis_method_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 3 | test_item_no | nvarchar(50) | Y |  |  |
| 4 | test_item_name | nvarchar(100) | Y |  |  |
| 5 | item_rm_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 6 | item_rm_code | varchar(50) | Y |  |  |
| 7 | item_rm_name | varchar(500) | Y |  |  |
| 8 | machine | nvarchar(100) | Y |  |  |
| 9 | serial_no | nvarchar(20) | Y |  |  |
| 10 | acceptance_criteria | nvarchar(100) | Y |  |  |
| 11 | sample_date | date | Y |  |  |
| 12 | lot_numner | nvarchar(50) | Y |  |  |
| 13 | dup_1_value | float | Y |  |  |
| 14 | dup_2_value | float | Y |  |  |
| 15 | diff_value | float | Y |  |  |
| 16 | evaluation_status | nvarchar(50) | Y |  |  |
| 17 | remark | nvarchar(255) | Y |  |  |
| 18 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 19 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 20 | update_by | nvarchar(25) | Y |  |  |
| 21 | update_date | datetime | Y |  |  |
| 22 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 23 | submit_status | nvarchar(25) | Y |  |  |
| 24 | submit_by | nvarchar(25) | Y |  |  |
| 25 | submit_date | datetime | Y |  |  |
| 26 | submit_remark | nvarchar(500) | Y |  |  |
| 27 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 28 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 29 | supervisor_submit_date | datetime | Y |  |  |
| 30 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_duplicate_test | CLUSTERED | PK | duplicate_test_data_id |  | 115/165/0/89 |

<a id="t_iqc_instrument_balance_performance"></a>
#### t_iqc_instrument_balance_performance

Rows: **23** · Size: 72 KB · Created: 2026-02-09 14:50:14 · Modified: 2026-11-10 12:53:02

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | instrument_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | model | nvarchar(100) | Y |  |  |
| 3 | scale_type | nvarchar(20) | Y |  |  |
| 4 | serial_no | nvarchar(100) | Y |  |  |
| 5 | certificate_no | nvarchar(100) | Y |  |  |
| 6 | standard_weight | nvarchar(50) | Y |  |  |
| 7 | conventional_mass | nvarchar(50) | Y |  |  |
| 8 | report_date | date | Y |  |  |
| 9 | weight_1 | float | Y |  |  |
| 10 | weight_2 | float | Y |  |  |
| 11 | weight_3 | float | Y |  |  |
| 12 | weight_4 | float | Y |  |  |
| 13 | weight_5 | float | Y |  |  |
| 14 | weight_6 | float | Y |  |  |
| 15 | weight_7 | float | Y |  |  |
| 16 | average_value | decimal(18,8) | Y |  |  |
| 17 | standard_value | decimal(18,8) | Y |  |  |
| 18 | result_status | nvarchar(10) | Y |  |  |
| 19 | remark | nvarchar(255) | Y |  |  |
| 20 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 21 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 22 | update_by | nvarchar(25) | Y |  |  |
| 23 | update_date | datetime | Y |  |  |
| 24 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 25 | submit_status | nvarchar(25) | Y |  |  |
| 26 | submit_by | nvarchar(25) | Y |  |  |
| 27 | submit_date | datetime | Y |  |  |
| 28 | submit_remark | nvarchar(500) | Y |  |  |
| 29 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 30 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 31 | supervisor_submit_date | datetime | Y |  |  |
| 32 | supervisor_submit_remark | nvarchar(500) | Y |  |  |
| 33 | cl_value | float | Y |  |  |
| 34 | uwl_value | float | Y |  |  |
| 35 | ucl_value | float | Y |  |  |
| 36 | lwl_value | float | Y |  |  |
| 37 | lcl_value | float | Y |  |  |
| 38 | sd_limit | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_instrument_balance_performance | CLUSTERED | PK | instrument_data_id |  | 97/372/0/70 |

<a id="t_iqc_instrument_biosensor"></a>
#### t_iqc_instrument_biosensor

Rows: **1** · Size: 72 KB · Created: 2025-12-18 09:31:43 · Modified: 2026-01-21 10:58:52

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | instrument_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | report_date | date | Y |  |  |
| 3 | machine_no | nvarchar(50) | Y |  |  |
| 4 | electrode_no | nvarchar(50) | Y |  |  |
| 5 | lot_nunber | nvarchar(50) | Y |  |  |
| 6 | msg_no_1 | float | Y |  |  |
| 7 | msg_no_2 | float | Y |  |  |
| 8 | msg_no_3 | float | Y |  |  |
| 9 | msg_no_4 | float | Y |  |  |
| 10 | msg_no_5 | float | Y |  |  |
| 11 | msg_no_6 | float | Y |  |  |
| 12 | msg_no_7 | float | Y |  |  |
| 13 | msg_no_8 | float | Y |  |  |
| 14 | msg_no_9 | float | Y |  |  |
| 15 | msg_no_10 | float | Y |  |  |
| 16 | msg_average | float | Y |  |  |
| 17 | msg_sdr | float | Y |  |  |
| 18 | msg_rsdr_percent | float | Y |  |  |
| 19 | msg_prsdr | float | Y |  |  |
| 20 | msg_horratr | float | Y |  |  |
| 21 | accuracy_rosdee | float | Y |  |  |
| 22 | accuracy_std_msg | float | Y |  |  |
| 23 | accuracy_std_addition | float | Y |  |  |
| 24 | accuracy_recovery_percent | float | Y |  |  |
| 25 | remark | nvarchar(255) | Y |  |  |
| 26 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 27 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 28 | update_by | nvarchar(25) | Y |  |  |
| 29 | update_date | datetime | Y |  |  |
| 30 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 31 | submit_status | nvarchar(25) | Y |  |  |
| 32 | submit_by | nvarchar(25) | Y |  |  |
| 33 | submit_date | datetime | Y |  |  |
| 34 | submit_remark | nvarchar(500) | Y |  |  |
| 35 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 36 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 37 | supervisor_submit_date | datetime | Y |  |  |
| 38 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_instrument_biosensor | CLUSTERED | PK | instrument_data_id |  | 0/0/0/0 |

<a id="t_iqc_instrument_ph"></a>
#### t_iqc_instrument_ph

Rows: **3** · Size: 72 KB · Created: 2025-12-17 14:03:14 · Modified: 2026-01-21 10:58:52

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | instrument_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | ph_meter_no | nvarchar(20) | Y |  |  |
| 3 | serial_no | nvarchar(50) | Y |  |  |
| 4 | report_date | date | Y |  |  |
| 5 | slope_ph_1 | float | Y |  |  |
| 6 | slope_ph_2 | float | Y |  |  |
| 7 | slope_ph_3 | float | Y |  |  |
| 8 | offset_ph_1 | float | Y |  |  |
| 9 | offset_ph_2 | float | Y |  |  |
| 10 | offset_ph_3 | float | Y |  |  |
| 11 | buffer_control_1 | nvarchar(50) | Y |  |  |
| 12 | buffer_control_2 | nvarchar(50) | Y |  |  |
| 13 | buffer_control_3 | nvarchar(50) | Y |  |  |
| 14 | buffer_control_4 | nvarchar(50) | Y |  |  |
| 15 | buffer_control_5 | nvarchar(50) | Y |  |  |
| 16 | recheck_buffer | float | Y |  |  |
| 17 | recheck_mv | float | Y |  |  |
| 18 | result_status | nvarchar(10) | Y |  |  |
| 19 | remark | nvarchar(255) | Y |  |  |
| 20 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 21 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 22 | update_by | nvarchar(25) | Y |  |  |
| 23 | update_date | datetime | Y |  |  |
| 24 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 25 | submit_status | nvarchar(25) | Y |  |  |
| 26 | submit_by | nvarchar(25) | Y |  |  |
| 27 | submit_date | datetime | Y |  |  |
| 28 | submit_remark | nvarchar(500) | Y |  |  |
| 29 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 30 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 31 | supervisor_submit_date | datetime | Y |  |  |
| 32 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_instrument_ph | CLUSTERED | PK | instrument_data_id |  | 17/101/0/5 |

<a id="t_iqc_machine_data"></a>
#### t_iqc_machine_data

Rows: **27** · Size: 72 KB · Created: 2026-02-24 13:18:29 · Modified: 2026-03-19 13:47:34

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | machine_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | iqc_type | nvarchar(20) | Y |  |  |
| 3 | iqc_lab | nvarchar(50) | Y |  |  |
| 4 | machine_name | nvarchar(50) | Y |  |  |
| 5 | machine_serial | nvarchar(50) | Y |  |  |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_machine_data | CLUSTERED | PK | machine_data_id |  | 0/299/0/12 |

<a id="t_iqc_micro_buffer"></a>
#### t_iqc_micro_buffer

Rows: **16** · Size: 72 KB · Created: 2026-02-09 11:28:44 · Modified: 2026-09-03 19:14:31

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | micro_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | analysis_date | date | Y |  |  |
| 3 | plate_no | nvarchar(10) | Y |  |  |
| 4 | diluent_name | nvarchar(50) | Y |  |  |
| 5 | volume_ml | float | Y |  |  |
| 6 | prepared_date | date | Y |  |  |
| 7 | test_item_name | nvarchar(200) | Y |  |  |
| 8 | analysis_result | nvarchar(50) | Y |  |  |
| 9 | summary_result | nvarchar(50) | Y |  |  |
| 10 | remark | nvarchar(255) | Y |  |  |
| 11 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 12 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 13 | update_by | nvarchar(25) | Y |  |  |
| 14 | update_date | datetime | Y |  |  |
| 15 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 16 | submit_status | nvarchar(25) | Y |  |  |
| 17 | submit_by | nvarchar(25) | Y |  |  |
| 18 | submit_date | datetime | Y |  |  |
| 19 | submit_remark | nvarchar(500) | Y |  |  |
| 20 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 21 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 22 | supervisor_submit_date | datetime | Y |  |  |
| 23 | supervisor_submit_remark | nvarchar(500) | Y |  |  |
| 24 | lot_diluent | nvarchar(50) | Y |  |  |
| 25 | naoh | nvarchar(50) | Y |  |  |
| 26 | kh2po4 | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_micro_buffer | CLUSTERED | PK | micro_data_id |  | 201/416/0/127 |

<a id="t_iqc_micro_instrument"></a>
#### t_iqc_micro_instrument

Rows: **1** · Size: 72 KB · Created: 2026-01-06 11:16:49 · Modified: 2026-01-21 10:58:52

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | micro_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | scale_model | nvarchar(50) | Y |  |  |
| 3 | serial_number | nvarchar(50) | Y |  |  |
| 4 | standard_weight | float | Y |  |  |
| 5 | certificate_no | nvarchar(50) | Y |  |  |
| 6 | conventional_mass | nvarchar(50) | Y |  |  |
| 7 | report_date | date | Y |  |  |
| 8 | weight_1 | float | Y |  |  |
| 9 | weight_2 | float | Y |  |  |
| 10 | weight_3 | float | Y |  |  |
| 11 | weight_4 | float | Y |  |  |
| 12 | weight_5 | float | Y |  |  |
| 13 | weight_6 | float | Y |  |  |
| 14 | weight_7 | float | Y |  |  |
| 15 | average_value | float | Y |  |  |
| 16 | sd_value | float | Y |  |  |
| 17 | result | nvarchar(20) | Y |  |  |
| 18 | remark | nvarchar(255) | Y |  |  |
| 19 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 20 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 21 | update_by | nvarchar(25) | Y |  |  |
| 22 | update_date | datetime | Y |  |  |
| 23 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 24 | submit_status | nvarchar(25) | Y |  |  |
| 25 | submit_by | nvarchar(25) | Y |  |  |
| 26 | submit_date | datetime | Y |  |  |
| 27 | submit_remark | nvarchar(500) | Y |  |  |
| 28 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 29 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 30 | supervisor_submit_date | datetime | Y |  |  |
| 31 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_micro_instrument | CLUSTERED | PK | micro_data_id |  | 0/1/0/0 |

<a id="t_iqc_micro_media"></a>
#### t_iqc_micro_media

Rows: **2** · Size: 72 KB · Created: 2026-01-06 10:50:17 · Modified: 2026-01-21 10:58:52

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | micro_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | analysis_date | date | Y |  |  |
| 3 | test_item_name | nvarchar(200) | Y |  |  |
| 4 | media_name | nvarchar(50) | Y |  |  |
| 5 | prepared_date | date | Y |  |  |
| 6 | lot_media | nvarchar(20) | Y |  |  |
| 7 | bottle_no | nvarchar(20) | Y |  |  |
| 8 | analysis_result | nvarchar(50) | Y |  |  |
| 9 | summary_result | nvarchar(50) | Y |  |  |
| 10 | remark | nvarchar(255) | Y |  |  |
| 11 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 12 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 13 | update_by | nvarchar(25) | Y |  |  |
| 14 | update_date | datetime | Y |  |  |
| 15 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 16 | submit_status | nvarchar(25) | Y |  |  |
| 17 | submit_by | nvarchar(25) | Y |  |  |
| 18 | submit_date | datetime | Y |  |  |
| 19 | submit_remark | nvarchar(500) | Y |  |  |
| 20 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 21 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 22 | supervisor_submit_date | datetime | Y |  |  |
| 23 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_micro_media | CLUSTERED | PK | micro_data_id |  | 3/56/0/4 |

<a id="t_iqc_qc_sample_data"></a>
#### t_iqc_qc_sample_data

Rows: **9** · Size: 72 KB · Created: 2025-12-08 15:22:38 · Modified: 2026-11-09 17:26:56

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | qc_sample_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | analysis_method_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 3 | test_item_no | nvarchar(50) | Y |  |  |
| 4 | test_item_name | nvarchar(100) | Y |  |  |
| 5 | item_rm_id | uniqueidentifier | N | FK→t_wms_item_rm.item_rm_id | DEFAULT (newid()) |
| 6 | item_rm_code | varchar(50) | Y |  |  |
| 7 | item_rm_name | varchar(500) | Y |  |  |
| 8 | sample_lot_number | nvarchar(20) | Y |  |  |
| 14 | cl_value | float | Y |  |  |
| 15 | uwl_value | float | Y |  |  |
| 16 | ucl_value | float | Y |  |  |
| 17 | lwl_value | float | Y |  |  |
| 18 | lcl_value | float | Y |  |  |
| 19 | remark | nvarchar(255) | Y |  |  |
| 20 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 21 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 22 | update_by | nvarchar(25) | Y |  |  |
| 23 | update_date | datetime | Y |  |  |
| 24 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 25 | status | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_qc_sample | CLUSTERED | PK | qc_sample_data_id |  | 88/187/0/14 |

Referenced by: `t_iqc_qc_sample_data_detail`(qc_sample_data_id)

<a id="t_iqc_qc_sample_data_detail"></a>
#### t_iqc_qc_sample_data_detail

Rows: **33** · Size: 72 KB · Created: 2025-12-09 10:30:45 · Modified: 2026-10-14 14:58:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | qc_sample_data_detail_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | qc_sample_data_id | uniqueidentifier | N | FK→t_iqc_qc_sample_data.qc_sample_data_id | DEFAULT (newid()) |
| 3 | sample_date | date | Y |  |  |
| 4 | lot_numner | nvarchar(50) | Y |  |  |
| 5 | result_value | float | Y |  |  |
| 6 | cl_value | float | Y |  |  |
| 7 | uwl_value | float | Y |  |  |
| 8 | ucl_value | float | Y |  |  |
| 9 | lwl_value | float | Y |  |  |
| 10 | lcl_value | float | Y |  |  |
| 11 | remark | nvarchar(255) | Y |  |  |
| 12 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 13 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 14 | update_by | nvarchar(25) | Y |  |  |
| 15 | update_date | datetime | Y |  |  |
| 16 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 17 | submit_status | nvarchar(25) | Y |  |  |
| 18 | submit_by | nvarchar(25) | Y |  |  |
| 19 | submit_date | datetime | Y |  |  |
| 20 | submit_remark | nvarchar(500) | Y |  |  |
| 21 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 22 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 23 | supervisor_submit_date | datetime | Y |  |  |
| 24 | supervisor_submit_remark | nvarchar(500) | Y |  |  |
| 25 | machine | nvarchar(100) | Y |  |  |
| 26 | serial_no | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_qc_sample_data_detail | CLUSTERED | PK | qc_sample_data_detail_id |  | 11/128/0/17 |

<a id="t_iqc_scale_data"></a>
#### t_iqc_scale_data

Rows: **24** · Size: 72 KB · Created: 2026-03-18 11:10:19 · Modified: 2026-03-18 11:10:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | scale_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | scale_type | nvarchar(10) | N |  |  |
| 3 | scale_name | nvarchar(50) | N |  |  |
| 4 | serial_no | nvarchar(50) | Y |  |  |
| 5 | standard_weight | nvarchar(10) | N |  |  |
| 6 | certificate_no | nvarchar(50) | Y |  |  |
| 7 | conventional_mass | nvarchar(10) | Y |  |  |
| 8 | lab_x_name | nvarchar(50) | Y |  |  |
| 9 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 10 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 11 | update_by | nvarchar(25) | Y |  |  |
| 12 | update_date | datetime | Y |  |  |
| 13 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_scale_data | CLUSTERED | PK | scale_data_id |  | 0/173/0/0 |

<a id="t_iqc_standard_bod"></a>
#### t_iqc_standard_bod

Rows: **80** · Size: 72 KB · Created: 2025-12-16 14:51:18 · Modified: 2026-01-21 10:58:52

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | standard_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | receive_date | date | Y |  |  |
| 3 | bod_do_meter_no | float | Y |  |  |
| 4 | bod_incubator_no | float | Y |  |  |
| 5 | bod_standard_bottle_in | datetime | Y |  |  |
| 6 | bod_standard_bottle_out | datetime | Y |  |  |
| 7 | bod_standard_bottle_no | float | Y |  |  |
| 8 | bod_standard_volume | float | Y |  |  |
| 9 | bod_standard_dilution | float | Y |  |  |
| 10 | bod_standard_do0_value | float | Y |  |  |
| 11 | bod_standard_do0_temp | float | Y |  |  |
| 12 | bod_standard_do5_value | float | Y |  |  |
| 13 | bod_standard_do5_temp | float | Y |  |  |
| 14 | bod_standard_do_diff | float | Y |  |  |
| 15 | bod_standard_calculate_value | float | Y |  |  |
| 16 | bod_blank_bottle_no | float | Y |  |  |
| 17 | bod_blank_volume | float | Y |  |  |
| 18 | bod_blank_dilution | float | Y |  |  |
| 19 | bod_blank_do0_value | float | Y |  |  |
| 20 | bod_blank_do0_temp | float | Y |  |  |
| 21 | bod_blank_do5_value | float | Y |  |  |
| 22 | bod_blank_do5_temp | float | Y |  |  |
| 23 | bod_blank_do_diff | float | Y |  |  |
| 24 | test_by | nvarchar(50) | Y |  |  |
| 25 | test_date | datetime | Y |  |  |
| 26 | remark | nvarchar(500) | Y |  |  |
| 35 | submit_status | nvarchar(25) | Y |  |  |
| 36 | submit_by | nvarchar(25) | Y |  |  |
| 37 | submit_date | datetime | Y |  |  |
| 38 | submit_remark | nvarchar(500) | Y |  |  |
| 39 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 40 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 41 | supervisor_submit_date | datetime | Y |  |  |
| 42 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_standard_bod | CLUSTERED | PK | standard_data_id |  | 2/4/0/0 |

<a id="t_iqc_standard_cod"></a>
#### t_iqc_standard_cod

Rows: **3** · Size: 72 KB · Created: 2025-12-16 14:53:04 · Modified: 2026-01-21 10:58:52

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | standard_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | receive_date | date | Y |  |  |
| 3 | cod_curve_0 | float | Y |  |  |
| 4 | cod_curve_15 | float | Y |  |  |
| 5 | cod_curve_30 | float | Y |  |  |
| 6 | cod_curve_45 | float | Y |  |  |
| 7 | cod_curve_60 | float | Y |  |  |
| 8 | cod_curve_90 | float | Y |  |  |
| 9 | cod_curve_r2 | float | Y |  |  |
| 10 | cod_standard_volume | float | Y |  |  |
| 11 | cod_standard_dilution | float | Y |  |  |
| 12 | cod_standard_ml_tested | float | Y |  |  |
| 13 | cod_standard_1 | float | Y |  |  |
| 14 | cod_standard_2 | float | Y |  |  |
| 15 | cod_standard_3 | float | Y |  |  |
| 16 | cod_standard_avg | float | Y |  |  |
| 17 | test_by | nvarchar(50) | Y |  |  |
| 18 | test_date | datetime | Y |  |  |
| 19 | remark | nvarchar(500) | Y |  |  |
| 20 | submit_status | nvarchar(25) | Y |  |  |
| 21 | submit_by | nvarchar(25) | Y |  |  |
| 22 | submit_date | datetime | Y |  |  |
| 23 | submit_remark | nvarchar(500) | Y |  |  |
| 24 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 25 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 26 | supervisor_submit_date | datetime | Y |  |  |
| 27 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_standard_cod | CLUSTERED | PK | standard_data_id |  | 1/8/0/0 |

<a id="t_iqc_standard_kf"></a>
#### t_iqc_standard_kf

Rows: **3** · Size: 72 KB · Created: 2026-03-23 10:42:37 · Modified: 2026-03-23 10:42:37

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | standard_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | machine_no | nvarchar(50) | Y |  |  |
| 3 | serial_number | nvarchar(50) | Y |  |  |
| 4 | report_date | date | Y |  |  |
| 5 | lot_no | nvarchar(100) | Y |  |  |
| 6 | sample_weight_1 | float | Y |  |  |
| 7 | sample_weight_2 | float | Y |  |  |
| 8 | h2o_1 | float | Y |  |  |
| 9 | h2o_2 | float | Y |  |  |
| 10 | h2o_3 | float | Y |  |  |
| 11 | h2o_average | float | Y |  |  |
| 12 | acceptance_criteria | nvarchar(50) | Y |  |  |
| 13 | sd_value | float | Y |  |  |
| 14 | rsd_value | float | Y |  |  |
| 15 | result_status | nvarchar(50) | Y |  |  |
| 16 | remark | nvarchar(255) | Y |  |  |
| 17 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 18 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 19 | update_by | nvarchar(25) | Y |  |  |
| 20 | update_date | datetime | Y |  |  |
| 21 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 22 | submit_status | nvarchar(25) | Y |  |  |
| 23 | submit_by | nvarchar(25) | Y |  |  |
| 24 | submit_date | datetime | Y |  |  |
| 25 | submit_remark | nvarchar(500) | Y |  |  |
| 26 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 27 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 28 | supervisor_submit_date | datetime | Y |  |  |
| 29 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_standard_kf | CLUSTERED | PK | standard_data_id |  | 14/51/0/6 |

<a id="t_iqc_standard_msg"></a>
#### t_iqc_standard_msg

Rows: **6** · Size: 72 KB · Created: 2026-03-23 10:39:28 · Modified: 2026-03-23 10:39:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | standard_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | report_date | date | Y |  |  |
| 3 | machine_no | nvarchar(50) | Y |  |  |
| 4 | serial_number | nvarchar(50) | Y |  |  |
| 5 | electrode_no | nvarchar(50) | Y |  |  |
| 6 | curve_blank | float | Y |  |  |
| 7 | curve_low | float | Y |  |  |
| 8 | curve_middle | float | Y |  |  |
| 9 | curve_high | float | Y |  |  |
| 10 | curve_r_value | float | Y |  |  |
| 11 | standard_check | float | Y |  |  |
| 12 | standard_check_diff | float | Y |  |  |
| 13 | result_status | varchar(20) | Y |  |  |
| 14 | remark | nvarchar(255) | Y |  |  |
| 15 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 16 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 17 | update_by | nvarchar(25) | Y |  |  |
| 18 | update_date | datetime | Y |  |  |
| 19 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 20 | submit_status | nvarchar(25) | Y |  |  |
| 21 | submit_by | nvarchar(25) | Y |  |  |
| 22 | submit_date | datetime | Y |  |  |
| 23 | submit_remark | nvarchar(500) | Y |  |  |
| 24 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 25 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 26 | supervisor_submit_date | datetime | Y |  |  |
| 27 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_standard_msg | CLUSTERED | PK | standard_data_id |  | 7/41/0/2 |

<a id="t_iqc_standard_nacl"></a>
#### t_iqc_standard_nacl

Rows: **5** · Size: 72 KB · Created: 2026-03-23 10:39:26 · Modified: 2026-03-23 10:39:26

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | standard_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | autotritator_serial | nvarchar(50) | Y |  |  |
| 3 | serial_number | nvarchar(50) | Y |  |  |
| 4 | report_date | date | Y |  |  |
| 5 | blank | nvarchar(50) | Y |  |  |
| 6 | standard | nvarchar(50) | Y |  |  |
| 7 | lot_number | nvarchar(50) | Y |  |  |
| 8 | factor | float | Y |  |  |
| 9 | sample | float | Y |  |  |
| 10 | ml_titrant | float | Y |  |  |
| 11 | recovery | float | Y |  |  |
| 12 | result_status | nvarchar(20) | Y |  |  |
| 13 | remark | nvarchar(255) | Y |  |  |
| 14 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 15 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 16 | update_by | nvarchar(25) | Y |  |  |
| 17 | update_date | datetime | Y |  |  |
| 18 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 19 | submit_status | nvarchar(25) | Y |  |  |
| 20 | submit_by | nvarchar(25) | Y |  |  |
| 21 | submit_date | datetime | Y |  |  |
| 22 | submit_remark | nvarchar(500) | Y |  |  |
| 23 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 24 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 25 | supervisor_submit_date | datetime | Y |  |  |
| 26 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_standard_nacl | CLUSTERED | PK | standard_data_id |  | 34/61/0/21 |

<a id="t_iqc_standard_nt"></a>
#### t_iqc_standard_nt

Rows: **2** · Size: 72 KB · Created: 2026-02-18 14:39:51 · Modified: 2026-02-18 14:39:51

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | standard_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | machine_no | nvarchar(50) | Y |  |  |
| 3 | serial_number | nvarchar(50) | Y |  |  |
| 4 | acceptance_criteria | nvarchar(50) | Y |  |  |
| 5 | report_date | date | Y |  |  |
| 6 | tritation | float | Y |  |  |
| 7 | blank | float | Y |  |  |
| 8 | h2so4 | float | Y |  |  |
| 9 | standard_msg | float | Y |  |  |
| 10 | standard_result | float | Y |  |  |
| 11 | recovery | float | Y |  |  |
| 12 | result_status | nvarchar(50) | Y |  |  |
| 13 | remark | nvarchar(255) | Y |  |  |
| 14 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 15 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 16 | update_by | nvarchar(25) | Y |  |  |
| 17 | update_date | datetime | Y |  |  |
| 18 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 19 | submit_status | nvarchar(25) | Y |  |  |
| 20 | submit_by | nvarchar(25) | Y |  |  |
| 21 | submit_date | datetime | Y |  |  |
| 22 | submit_remark | nvarchar(500) | Y |  |  |
| 23 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 24 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 25 | supervisor_submit_date | datetime | Y |  |  |
| 26 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_standard_nt | CLUSTERED | PK | standard_data_id |  | 0/11/0/0 |

<a id="t_iqc_standard_oil"></a>
#### t_iqc_standard_oil

Rows: **2** · Size: 72 KB · Created: 2025-12-16 15:10:15 · Modified: 2026-01-21 10:58:52

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | standard_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | receive_date | date | Y |  |  |
| 3 | oil_analyzer_no | nchar(10) | Y |  |  |
| 4 | oil_standard_value | float | Y |  |  |
| 5 | oil_standard_ppm_value | float | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | submit_status | nvarchar(25) | Y |  |  |
| 10 | submit_by | nvarchar(25) | Y |  |  |
| 11 | submit_date | datetime | Y |  |  |
| 12 | submit_remark | nvarchar(500) | Y |  |  |
| 13 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 14 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 15 | supervisor_submit_date | datetime | Y |  |  |
| 16 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_standard_oil | CLUSTERED | PK | standard_data_id |  | 2/8/0/0 |

<a id="t_iqc_standard_ph"></a>
#### t_iqc_standard_ph

Rows: **5** · Size: 72 KB · Created: 2025-12-18 10:32:40 · Modified: 2026-01-21 10:58:52

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | standard_data_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | ph_meter_no | nvarchar(50) | Y |  |  |
| 3 | serial_number | nvarchar(50) | Y |  |  |
| 4 | buffer_name | nvarchar(50) | Y |  |  |
| 5 | acceptance_criteria | nvarchar(50) | Y |  |  |
| 6 | report_date | date | Y |  |  |
| 7 | lot_number | nvarchar(100) | Y |  |  |
| 8 | ph_result | float | Y |  |  |
| 9 | accuracy | float | Y |  |  |
| 10 | result_status | nvarchar(20) | Y |  |  |
| 11 | remark | nvarchar(255) | Y |  |  |
| 12 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 13 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 14 | update_by | nvarchar(25) | Y |  |  |
| 15 | update_date | datetime | Y |  |  |
| 16 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 17 | submit_status | nvarchar(25) | Y |  |  |
| 18 | submit_by | nvarchar(25) | Y |  |  |
| 19 | submit_date | datetime | Y |  |  |
| 20 | submit_remark | nvarchar(500) | Y |  |  |
| 21 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 22 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 23 | supervisor_submit_date | datetime | Y |  |  |
| 24 | supervisor_submit_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_iqc_standard_ph | CLUSTERED | PK | standard_data_id |  | 59/83/0/48 |

### Module: Instrument interface (LabX staging)

<a id="t_host_lims_lab_chemical_dry_basis"></a>
#### t_host_lims_lab_chemical_dry_basis

Rows: **5** · Size: 72 KB · Created: 2026-02-06 13:38:20 · Modified: 2026-04-07 15:42:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | barcode | nvarchar(100) | Y |  |  |
| 3 | receiver_no | nvarchar(10) | Y |  |  |
| 4 | m0 | float | Y |  |  |
| 5 | m1 | float | Y |  |  |
| 6 | m2 | float | Y |  |  |
| 7 | temp | float | Y |  |  |
| 8 | time | float | Y |  |  |
| 9 | balance_no | nvarchar(50) | Y |  |  |
| 10 | oven_no | nvarchar(50) | Y |  |  |
| 11 | analysis_date | nvarchar(25) | Y |  |  |
| 12 | test_by | nvarchar(50) | Y |  |  |
| 13 | test_date | datetime | Y |  |  |
| 14 | item_rm_code | nvarchar(50) | Y |  |  |
| 15 | lot_number | nvarchar(50) | Y |  |  |
| 16 | mfg_date | date | Y |  |  |
| 17 | line | nvarchar(50) | Y |  |  |
| 18 | building | nvarchar(50) | Y |  |  |
| 19 | is_interface | bit | Y |  |  |
| 20 | type | nvarchar(20) | Y |  |  |
| 21 | interface_date | datetime | Y |  | DEFAULT (getdate()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_lims_lab_chemical_dry_basis | CLUSTERED | PK | data_id |  | 4/7/0/4 |

<a id="t_host_lims_lab_chemical_fat"></a>
#### t_host_lims_lab_chemical_fat

Rows: **37** · Size: 72 KB · Created: 2026-02-06 13:38:31 · Modified: 2026-04-07 15:42:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | barcode | nvarchar(100) | Y |  |  |
| 3 | beaker_no | nvarchar(50) | Y |  |  |
| 4 | m0 | float | Y |  |  |
| 5 | m1 | float | Y |  |  |
| 6 | m2 | float | Y |  |  |
| 7 | analysis_date | nvarchar(25) | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | item_rm_code | nvarchar(50) | Y |  |  |
| 11 | lot_number | nvarchar(50) | Y |  |  |
| 12 | mfg_date | date | Y |  |  |
| 13 | line | nvarchar(50) | Y |  |  |
| 14 | building | nvarchar(50) | Y |  |  |
| 15 | is_interface | bit | Y |  |  |
| 16 | type | nvarchar(20) | Y |  |  |
| 17 | interface_date | datetime | Y |  | DEFAULT (getdate()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_lims_lab_chemical_fat | CLUSTERED | PK | data_id |  | 64/10/0/64 |

<a id="t_host_lims_lab_chemical_kf"></a>
#### t_host_lims_lab_chemical_kf

Rows: **14** · Size: 72 KB · Created: 2026-02-06 13:38:38 · Modified: 2026-04-07 15:00:07

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | barcode | nvarchar(100) | Y |  |  |
| 3 | number | nvarchar(5) | Y |  |  |
| 4 | h2o_value | float | Y |  |  |
| 5 | weight_value | float | Y |  |  |
| 6 | analysis_date | nvarchar(25) | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | item_rm_code | nvarchar(50) | Y |  |  |
| 10 | lot_number | nvarchar(50) | Y |  |  |
| 11 | mfg_date | date | Y |  |  |
| 12 | line | nvarchar(50) | Y |  |  |
| 13 | building | nvarchar(50) | Y |  |  |
| 14 | is_interface | bit | Y |  |  |
| 15 | type | nvarchar(20) | Y |  |  |
| 16 | interface_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_lims_lab_chemical_kf | CLUSTERED | PK | data_id |  | 0/6/0/0 |

<a id="t_host_lims_lab_chemical_lod"></a>
#### t_host_lims_lab_chemical_lod

Rows: **138** · Size: 72 KB · Created: 2026-02-06 13:38:45 · Modified: 2026-04-07 15:42:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | barcode | nvarchar(100) | Y |  |  |
| 3 | receiver_no | nvarchar(10) | Y |  |  |
| 4 | m0 | float | Y |  |  |
| 5 | m1 | float | Y |  |  |
| 6 | m2 | float | Y |  |  |
| 7 | temp | float | Y |  |  |
| 8 | time | float | Y |  |  |
| 9 | balance_no | nvarchar(50) | Y |  |  |
| 10 | oven_no | nvarchar(50) | Y |  |  |
| 11 | analysis_date | nvarchar(25) | Y |  |  |
| 12 | test_by | nvarchar(50) | Y |  |  |
| 13 | test_date | datetime | Y |  |  |
| 14 | item_rm_code | nvarchar(50) | Y |  |  |
| 15 | lot_number | nvarchar(50) | Y |  |  |
| 16 | mfg_date | date | Y |  |  |
| 17 | line | nvarchar(50) | Y |  |  |
| 18 | building | nvarchar(50) | Y |  |  |
| 19 | is_interface | bit | Y |  |  |
| 20 | type | nvarchar(20) | Y |  |  |
| 21 | interface_date | datetime | Y |  | DEFAULT (getdate()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_lims_lab_chemical_lod_1 | CLUSTERED | PK | data_id |  | 258/151/0/258 |

<a id="t_host_lims_lab_chemical_moisture"></a>
#### t_host_lims_lab_chemical_moisture

Rows: **61** · Size: 72 KB · Created: 2026-09-24 14:11:11 · Modified: 2026-09-24 14:33:09

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | barcode | nvarchar(200) | Y |  |  |
| 3 | receiver_no | nvarchar(50) | Y |  |  |
| 4 | m0 | float | Y |  |  |
| 5 | m1 | float | Y |  |  |
| 6 | m2 | float | Y |  |  |
| 7 | temp | float | Y |  |  |
| 8 | time | float | Y |  |  |
| 9 | balance_no | nvarchar(50) | Y |  |  |
| 10 | oven_no | nvarchar(50) | Y |  |  |
| 11 | analysis_date | nvarchar(50) | Y |  |  |
| 12 | test_by | nvarchar(50) | Y |  |  |
| 13 | test_date | datetime | Y |  |  |
| 14 | item_rm_code | nvarchar(50) | Y |  |  |
| 15 | lot_number | nvarchar(50) | Y |  |  |
| 16 | mfg_date | date | Y |  |  |
| 17 | line | nvarchar(50) | Y |  |  |
| 18 | building | nvarchar(50) | Y |  |  |
| 19 | is_interface | bit | Y |  |  |
| 20 | type | nvarchar(10) | Y |  |  |
| 21 | interface_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_lims_lab_chemical_moisture | CLUSTERED | PK | data_id |  | 123/90/0/124 |

<a id="t_host_lims_lab_chemical_msg"></a>
#### t_host_lims_lab_chemical_msg

Rows: **16** · Size: 72 KB · Created: 2026-02-06 13:38:53 · Modified: 2026-04-07 15:42:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | barcode | nvarchar(100) | Y |  |  |
| 3 | dilution | float | Y |  |  |
| 4 | sample_weight | float | Y |  |  |
| 5 | analysis_date | nvarchar(25) | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | item_rm_code | nvarchar(50) | Y |  |  |
| 9 | lot_number | nvarchar(50) | Y |  |  |
| 10 | mfg_date | date | Y |  |  |
| 11 | line | nvarchar(50) | Y |  |  |
| 12 | building | nvarchar(50) | Y |  |  |
| 13 | is_interface | bit | Y |  |  |
| 14 | type | nvarchar(20) | Y |  |  |
| 15 | interface_date | datetime | Y |  | DEFAULT (getdate()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_lims_lab_chemical_msg | CLUSTERED | PK | data_id |  | 0/1/0/0 |

<a id="t_host_lims_lab_chemical_nacl"></a>
#### t_host_lims_lab_chemical_nacl

Rows: **72** · Size: 72 KB · Created: 2026-02-06 13:39:00 · Modified: 2026-04-07 15:42:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | sample_id | nvarchar(100) | Y |  |  |
| 3 | barcode | nvarchar(100) | Y |  |  |
| 4 | r1 | float | Y |  |  |
| 5 | r2 | float | Y |  |  |
| 6 | r3 | float | Y |  |  |
| 7 | r4 | float | Y |  |  |
| 8 | start_time | nvarchar(25) | Y |  |  |
| 9 | test_by | nvarchar(50) | Y |  |  |
| 10 | test_date | datetime | Y |  |  |
| 11 | item_rm_code | nvarchar(50) | Y |  |  |
| 12 | lot_number | nvarchar(50) | Y |  |  |
| 13 | mfg_date | date | Y |  |  |
| 14 | line | nvarchar(50) | Y |  |  |
| 15 | building | nvarchar(50) | Y |  |  |
| 16 | is_interface | bit | Y |  |  |
| 17 | type | nvarchar(20) | Y |  |  |
| 18 | interface_date | datetime | Y |  | DEFAULT (getdate()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_lims_lab_chemical_nacl_1 | CLUSTERED | PK | data_id |  | 138/25/0/138 |

<a id="t_host_lims_lab_chemical_nacl_weight"></a>
#### t_host_lims_lab_chemical_nacl_weight

Rows: **2,062** · Size: 904 KB · Created: 2026-02-06 13:39:16 · Modified: 2026-04-07 15:42:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | barcode | nvarchar(100) | Y |  |  |
| 3 | dilution | float | Y |  |  |
| 4 | mv | float | Y |  |  |
| 5 | pipette | float | Y |  |  |
| 6 | sample_weight | float | Y |  |  |
| 7 | analysis_date | nvarchar(25) | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | item_rm_code | nvarchar(50) | Y |  |  |
| 11 | lot_number | nvarchar(50) | Y |  |  |
| 12 | mfg_date | date | Y |  |  |
| 13 | line | nvarchar(50) | Y |  |  |
| 14 | building | nvarchar(50) | Y |  |  |
| 15 | is_interface | bit | Y |  |  |
| 16 | type | nvarchar(20) | Y |  |  |
| 17 | interface_date | datetime | Y |  | DEFAULT (getdate()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_lims_lab_chemical_nacl_weight | CLUSTERED | PK | data_id |  | 126/21/0/126 |

<a id="t_host_lims_lab_chemical_ph"></a>
#### t_host_lims_lab_chemical_ph

Rows: **1,758** · Size: 776 KB · Created: 2026-02-06 13:39:14 · Modified: 2026-04-07 15:42:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | barcode | nvarchar(100) | Y |  |  |
| 3 | ph_value | float | Y |  |  |
| 4 | temp_value | float | Y |  |  |
| 5 | analysis_date | nvarchar(25) | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | meter_no | nvarchar(50) | Y |  |  |
| 9 | item_rm_code | nvarchar(50) | Y |  |  |
| 10 | lot_number | nvarchar(50) | Y |  |  |
| 11 | mfg_date | date | Y |  |  |
| 12 | line | nvarchar(50) | Y |  |  |
| 13 | building | nvarchar(50) | Y |  |  |
| 14 | is_interface | bit | Y |  |  |
| 15 | type | nvarchar(20) | Y |  |  |
| 16 | interface_date | datetime | Y |  | DEFAULT (getdate()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_lims_lab_chemical_ph | CLUSTERED | PK | data_id |  | 1091/620/0/1091 |

<a id="t_host_lims_lab_chemical_ph_meter"></a>
#### t_host_lims_lab_chemical_ph_meter

Rows: **52** · Size: 72 KB · Created: 2026-02-27 11:09:44 · Modified: 2026-04-07 15:42:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | offset_24 | float | Y |  |  |
| 3 | offset_47 | float | Y |  |  |
| 4 | offset_710 | float | Y |  |  |
| 5 | slope_24 | float | Y |  |  |
| 6 | slope_47 | float | Y |  |  |
| 7 | slope_710 | float | Y |  |  |
| 8 | analysis_date | nvarchar(25) | N |  |  |
| 9 | test_by | nvarchar(50) | Y |  |  |
| 10 | test_date | datetime | Y |  |  |
| 11 | is_interface | bit | Y |  |  |
| 12 | type | nvarchar(20) | Y |  |  |
| 13 | interface_date | datetime | Y |  | DEFAULT (getdate()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_lims_chemical_ph_meter | CLUSTERED | PK | data_id |  | 2/3/0/2 |

<a id="t_host_lims_lab_repeateability_test"></a>
#### t_host_lims_lab_repeateability_test

Rows: **422** · Size: 72 KB · Created: 2026-02-27 11:09:23 · Modified: 2026-04-07 15:37:37

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | standard | float | Y |  |  |
| 3 | standard_weight | nvarchar(20) | Y |  |  |
| 4 | instrument_name | nvarchar(20) | Y |  |  |
| 5 | sample_no | nvarchar(10) | Y |  |  |
| 6 | net_weight | float | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | is_interface | bit | Y |  |  |
| 10 | type | nvarchar(20) | Y |  |  |
| 11 | interface_date | datetime | Y |  | DEFAULT (getdate()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_lims_repeateability_test | CLUSTERED | PK | data_id |  | 68/80/0/69 |

### Module: Interface / OCR

<a id="t_interface_datamap_detail"></a>
#### t_interface_datamap_detail

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:50:38 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | record_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | datamap_name | varchar(50) | N |  |  |
| 3 | position | int | N |  |  |
| 4 | field_name | varchar(50) | N |  |  |
| 5 | type | varchar(20) | N |  |  |
| 6 | lenght | int | Y |  |  |
| 7 | is_default | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 8 | default_value | varchar(50) | Y |  |  |
| 9 | is_require | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 10 | is_running | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 11 | format_running | nvarchar(20) | Y |  |  |
| 12 | lenght_running | int | Y |  |  |
| 13 | column_reference | varchar(50) | Y |  |  |
| 14 | format_datetime | nvarchar(50) | Y |  |  |
| 15 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 16 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM') |
| 17 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_interface_datamap_detail | CLUSTERED | PK | record_id |  | 0/0/0/0 |

<a id="t_interface_datamap_header"></a>
#### t_interface_datamap_header

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:50:30 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | record_id | varchar(50) | N | PK | DEFAULT (newid()) |
| 2 | datamap_name | varchar(50) | N |  |  |
| 3 | process_type | varchar(50) | N |  |  |
| 4 | process_sub | varchar(50) | N |  |  |
| 5 | action_code | varchar(50) | N |  |  |
| 6 | how_many_field | int | N |  |  |
| 7 | direction | varchar(50) | N |  |  |
| 8 | interface_type | varchar(5) | N |  |  |
| 9 | is_active | varchar(3) | N |  | DEFAULT ('YES') |
| 10 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 11 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM') |
| 12 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_interface_datamap_header | CLUSTERED | PK | record_id |  | 0/0/0/0 |

<a id="t_interface_datamap_require"></a>
#### t_interface_datamap_require

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:50:21 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | record_id | varchar(50) | N | PK | DEFAULT (newid()) |
| 2 | process_sub | varchar(50) | N |  |  |
| 3 | field_name | varchar(50) | N |  |  |
| 4 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 5 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM') |
| 6 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_interface_datamap_require | CLUSTERED | PK | record_id |  | 0/0/0/0 |

<a id="t_interface_folder"></a>
#### t_interface_folder

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:51:30 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | record_id | varchar(50) | N | PK | DEFAULT (newid()) |
| 2 | interface_type | nvarchar(50) | N |  |  |
| 3 | interface_folder | nvarchar(100) | N |  |  |
| 4 | complete_folder | nvarchar(100) | N |  |  |
| 5 | error_folder | nvarchar(100) | N |  |  |
| 6 | export_folder | nvarchar(100) | Y |  |  |
| 7 | export_server_name | nvarchar(50) | Y |  |  |
| 8 | export_window_user | nvarchar(50) | Y |  |  |
| 9 | export_window_password | nvarchar(50) | Y |  |  |
| 10 | delimited_with | nvarchar(5) | N |  |  |
| 11 | sequence | int | N |  | DEFAULT ((0)) |
| 12 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 13 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM') |
| 14 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_interface_folder | CLUSTERED | PK | record_id |  | 0/0/0/0 |

<a id="t_interface_general"></a>
#### t_interface_general

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:51:23 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | record_id | varchar(50) | N | PK | DEFAULT (newid()) |
| 2 | interval_upload_sec | int | N |  | DEFAULT ((0)) |
| 3 | interval_download_sec | int | N |  | DEFAULT ((0)) |
| 4 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 5 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM') |
| 6 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_interface_general | CLUSTERED | PK | record_id |  | 0/0/0/0 |

<a id="t_interface_lims_labx_folder"></a>
#### t_interface_lims_labx_folder

Rows: **11** · Size: 72 KB · Created: 2025-03-18 12:09:39 · Modified: 2025-03-18 12:09:39

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | data_id | int | N | PK | IDENTITY |
| 2 | analysis_type | nvarchar(50) | Y |  |  |
| 3 | directory_path | nvarchar(250) | Y |  |  |
| 4 | prefix_file_name | nvarchar(50) | Y |  |  |
| 5 | file_extension | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_interface_lims_labx_folder | CLUSTERED | PK | data_id |  | 0/49/0/1 |

<a id="t_interface_lims_ocr_callback"></a>
#### t_interface_lims_ocr_callback

Rows: **30** · Size: 344 KB · Created: 2026-06-09 11:12:17 · Modified: 2026-09-10 11:01:18

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | callback_id | uniqueidentifier | N | PK | DEFAULT (newsequentialid()) |
| 2 | job_task_id | nvarchar(100) | N |  |  |
| 3 | create_by | nvarchar(25) | Y |  |  |
| 4 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 7 | is_interface | bit | Y |  | DEFAULT ((0)) |
| 8 | idempotency_key | nvarchar(100) | Y |  |  |
| 9 | request_hash | char(64) | Y |  |  |
| 10 | interface_status | varchar(25) | Y |  |  |
| 11 | interface_summary_json | nvarchar(max) | Y |  |  |
| 12 | source_summary_json | nvarchar(max) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_ocr_callback | CLUSTERED | PK | callback_id |  | 120/46/32/83 |
| uq_ocr_callback_idempotency_key | NONCLUSTERED | UQ | idempotency_key WHERE ([idempotency_key] IS NOT NULL) |  | 31/0/0/35 |
| idx_ocr_callback_job_task_id | NONCLUSTERED |  | job_task_id |  | 1/2/0/46 |

Referenced by: `t_interface_lims_ocr_result`(callback_id)

Check constraints: `ck_ocr_callback_idempotency_pair` ([idempotency_key] IS NULL AND [request_hash] IS NULL OR [idempotency_key] IS NOT NULL AND [request_hash] IS NOT NULL)

<a id="t_interface_lims_ocr_config_api"></a>
#### t_interface_lims_ocr_config_api

Rows: **1** · Size: 72 KB · Created: 2026-07-21 13:08:27 · Modified: 2026-09-30 10:36:05

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | config_id | uniqueidentifier | N | PK | DEFAULT (newsequentialid()) |
| 2 | is_enabled | bit | N |  | DEFAULT ((1)) |
| 3 | input_ocr_url | nvarchar(500) | N |  |  |
| 4 | callback_url | nvarchar(500) | Y |  |  |
| 5 | inbound_directory | nvarchar(500) | N |  |  |
| 6 | processing_directory | nvarchar(500) | N |  |  |
| 7 | success_directory | nvarchar(500) | N |  |  |
| 8 | error_directory | nvarchar(500) | N |  |  |
| 9 | flow_id | nvarchar(100) | Y |  |  |
| 10 | interval_seconds | int | N |  | DEFAULT ((30)) |
| 11 | is_interface | bit | N |  | DEFAULT ((0)) |
| 12 | create_by | nvarchar(25) | Y |  |  |
| 13 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 14 | input_ocr_file_url | nvarchar(500) | Y |  |  |
| 15 | submission_mode | nvarchar(20) | N |  | DEFAULT (N'path') |
| 16 | input_ocr_file_field_name | nvarchar(100) | N |  | DEFAULT (N'file') |
| 17 | input_ocr_bearer_token | nvarchar(2000) | Y |  |  |
| 18 | update_master_url | nvarchar(500) | Y |  |  |
| 19 | get_result_ocr_url | nvarchar(500) | Y |  |  |
| 20 | feedback_url | nvarchar(500) | Y |  |  |
| 21 | document_host_directory | nvarchar(500) | Y |  |  |
| 22 | document_web_path | nvarchar(500) | Y |  |  |
| 23 | document_group | nvarchar(64) | Y |  |  |
| 24 | file_stable_seconds | int | N |  | DEFAULT ((5)) |
| 25 | max_send_attempts | int | N |  | DEFAULT ((3)) |
| 26 | retry_delay_seconds | int | N |  | DEFAULT ((5)) |
| 27 | request_timeout_seconds | int | N |  | DEFAULT ((60)) |
| 28 | invalid_type_directory | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_interface_lims_ocr_config_api | CLUSTERED | PK | config_id |  | 21/14945/0/17 |

<a id="t_interface_lims_ocr_log"></a>
#### t_interface_lims_ocr_log

Rows: **50** · Size: 744 KB · Created: 2026-07-21 13:23:24 · Modified: 2026-09-10 10:58:01

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | log_id | uniqueidentifier | N | PK | DEFAULT (newsequentialid()) |
| 2 | api_name | nvarchar(100) | N |  |  |
| 3 | request_url | nvarchar(500) | Y |  |  |
| 4 | flow_id | nvarchar(100) | Y |  |  |
| 5 | job_task_id | nvarchar(100) | Y |  |  |
| 6 | request_payload | nvarchar(max) | Y |  |  |
| 7 | response_status_code | int | Y |  |  |
| 8 | response_payload | nvarchar(max) | Y |  |  |
| 9 | is_success | bit | N |  | DEFAULT ((0)) |
| 10 | error_message | nvarchar(max) | Y |  |  |
| 11 | source_system | nvarchar(50) | Y |  |  |
| 12 | is_interface | bit | N |  | DEFAULT ((0)) |
| 13 | create_by | nvarchar(25) | Y |  |  |
| 14 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 15 | file_path | nvarchar(500) | Y |  |  |
| 16 | attempt_count | int | N |  | DEFAULT ((0)) |
| 17 | final_path | nvarchar(500) | Y |  |  |
| 18 | completed_date | datetime | Y |  |  |
| 19 | work_status | nvarchar(50) | N |  | DEFAULT ('submitted') |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_interface_lims_ocr_log | CLUSTERED | PK | log_id |  | 56/20709/85/91 |
| ix_t_interface_lims_ocr_log_create_date | NONCLUSTERED |  | create_date DESC |  | 0/84/0/53 |
| ix_t_interface_lims_ocr_log_job_task_id | NONCLUSTERED |  | job_task_id |  | 1/0/0/71 |
| ix_t_interface_lims_ocr_log_flow_id | NONCLUSTERED |  | flow_id |  | 0/1/0/53 |

<a id="t_interface_lims_ocr_result"></a>
#### t_interface_lims_ocr_result

Rows: **30** · Size: 568 KB · Created: 2026-06-09 11:12:17 · Modified: 2026-09-10 11:01:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | result_id | uniqueidentifier | N | PK | DEFAULT (newsequentialid()) |
| 2 | callback_id | uniqueidentifier | N | FK→t_interface_lims_ocr_callback.callback_id |  |
| 3 | page_id | int | N |  |  |
| 4 | tracking_id | nvarchar(100) | Y |  |  |
| 5 | tracking_status | nvarchar(50) | N |  |  |
| 6 | product_name | nvarchar(255) | Y |  |  |
| 7 | document_type | nvarchar(100) | Y |  |  |
| 8 | supplier_name | nvarchar(255) | Y |  |  |
| 9 | lot_number | nvarchar(100) | Y |  |  |
| 10 | origin_supplier_name | nvarchar(255) | Y |  |  |
| 11 | origin_product_name | nvarchar(255) | Y |  |  |
| 12 | expiry_date | date | Y |  |  |
| 13 | mfg_date | date | Y |  |  |
| 14 | internal_lot | nvarchar(50) | Y |  |  |
| 15 | quantity | decimal(18,4) | Y |  |  |
| 16 | create_by | nvarchar(25) | Y |  |  |
| 17 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 20 | is_interface | bit | Y |  | DEFAULT ((0)) |
| 21 | file_id | varchar(100) | Y |  |  |
| 22 | status | nvarchar(50) | Y |  |  |
| 23 | document_classification | nvarchar(100) | Y |  |  |
| 24 | quantity_uom | varchar(25) | Y |  |  |
| 25 | confident_json | nvarchar(max) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_ocr_result | CLUSTERED | PK | result_id |  | 125/159/31/61 |
| uq_ocr_result_callback_page | NONCLUSTERED | UQ | callback_id,page_id |  | 26/0/0/46 |
| idx_ocr_result_callback_id | NONCLUSTERED |  | callback_id |  | 6/0/0/46 |
| idx_ocr_result_tracking_id | NONCLUSTERED |  | tracking_id |  | 1/6/0/56 |
| idx_ocr_result_tracking_status | NONCLUSTERED |  | tracking_status |  | 0/0/0/56 |
| idx_ocr_result_lot_number | NONCLUSTERED |  | lot_number |  | 0/0/0/56 |
| idx_ocr_result_expiry_date | NONCLUSTERED |  | expiry_date |  | 0/44/0/56 |

Referenced by: `t_interface_lims_ocr_result_item`(result_id)

<a id="t_interface_lims_ocr_result_item"></a>
#### t_interface_lims_ocr_result_item

Rows: **302** · Size: 352 KB · Created: 2026-06-09 11:23:47 · Modified: 2026-11-17 11:42:31

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_id | uniqueidentifier | N | PK | DEFAULT (newsequentialid()) |
| 2 | result_id | uniqueidentifier | N | FK→t_interface_lims_ocr_result.result_id |  |
| 3 | seq | int | N |  |  |
| 4 | parameter_name | nvarchar(255) | N |  |  |
| 5 | result | nvarchar(50) | Y |  |  |
| 6 | uom | nvarchar(25) | Y |  |  |
| 7 | create_by | nvarchar(25) | Y |  |  |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 11 | is_interface | bit | Y |  | DEFAULT ((0)) |
| 12 | feedback_update_by | nvarchar(25) | Y |  |  |
| 13 | feedback_update_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_ocr_item | CLUSTERED | PK | item_id |  | 18/131/26/54 |
| uq_ocr_item_result_seq | NONCLUSTERED | UQ | result_id,seq |  | 38/0/0/54 |
| idx_ocr_item_result_id | NONCLUSTERED |  | result_id |  | 61/2/0/54 |
| idx_ocr_item_parameter_name | NONCLUSTERED |  | parameter_name |  | 0/1/0/54 |

<a id="t_interface_process"></a>
#### t_interface_process

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:51:13 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | reccord_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | process_type | varchar(50) | N |  |  |
| 3 | description | nvarchar(100) | N |  |  |
| 4 | process_step_1 | varchar(50) | N |  |  |
| 5 | table_process_step_1 | varchar(50) | N |  |  |
| 6 | process_step_2 | varchar(50) | Y |  |  |
| 7 | table_process_step_2 | varchar(50) | Y |  |  |
| 8 | process_step_3 | varchar(50) | Y |  |  |
| 9 | table_process_step_3 | varchar(50) | Y |  |  |
| 10 | process_step_4 | varchar(50) | Y |  |  |
| 11 | table_process_step_4 | varchar(50) | Y |  |  |
| 12 | process_step_5 | varchar(50) | Y |  |  |
| 13 | table_process_step_5 | varchar(50) | Y |  |  |
| 14 | final_step | varchar(50) | Y |  |  |
| 15 | file_extension | varchar(10) | N |  |  |
| 16 | priority | int | N |  |  |
| 17 | complete_file_extension | varchar(10) | N |  |  |
| 18 | error_file_extension | varchar(10) | N |  |  |
| 19 | allow_error | nvarchar(3) | Y |  |  |
| 20 | on_error_stop | varchar(10) | Y |  |  |
| 21 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 22 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM') |
| 23 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_interface_process | CLUSTERED | PK | reccord_id |  | 0/0/0/0 |

<a id="t_interface_process_log_execute"></a>
#### t_interface_process_log_execute

Rows: **1,503** · Size: 1,224 KB · Created: 2020-08-05 19:41:33 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | inf_log_id | uniqueidentifier | N | PK |  |
| 2 | process | nvarchar(50) | N |  |  |
| 3 | host_record_id | nvarchar(50) | N |  |  |
| 4 | data_number | nvarchar(50) | N |  |  |
| 5 | error_code | nvarchar(100) | Y |  |  |
| 6 | error_msg | nvarchar(500) | Y |  |  |
| 7 | data_1 | nvarchar(1000) | Y |  |  |
| 8 | data_2 | nvarchar(1000) | Y |  |  |
| 9 | data_3 | nvarchar(1000) | Y |  |  |
| 10 | data_4 | nvarchar(1000) | Y |  |  |
| 11 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 12 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_interface_process_log_execute | CLUSTERED | PK | inf_log_id |  | 0/0/0/0 |

<a id="t_interface_process_log_result"></a>
#### t_interface_process_log_result

Rows: **0** · Size: 0 KB · Created: 2020-04-03 09:47:14 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | log_result_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | log_type | varchar(50) | Y |  |  |
| 3 | interface_process | nvarchar(100) | Y |  |  |
| 4 | result_status | nvarchar(50) | N |  |  |
| 5 | error_code | nvarchar(100) | Y |  |  |
| 6 | error_msg | nvarchar(500) | Y |  |  |
| 7 | description | nvarchar(500) | Y |  |  |
| 8 | file_name | nvarchar(255) | Y |  |  |
| 9 | path_file | nvarchar(500) | Y |  |  |
| 10 | device | nvarchar(50) | N |  |  |
| 11 | create_date | datetime | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_interface_log_import_result | CLUSTERED | PK | log_result_id |  | 0/0/0/0 |

<a id="t_interface_running_number"></a>
#### t_interface_running_number

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:51:01 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | inf_running_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | datamap_name | varchar(50) | N |  |  |
| 3 | field_name | varchar(50) | N |  |  |
| 4 | last_running_number | nvarchar(40) | N |  |  |
| 5 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 6 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM') |
| 7 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_interface_running_number | CLUSTERED | PK | inf_running_id |  | 0/0/0/0 |

### Module: Inventory - reserve sample

<a id="t_inv_disposal_request"></a>
#### t_inv_disposal_request

Rows: **4** · Size: 216 KB · Created: 2026-09-02 16:14:06 · Modified: 2026-09-02 16:14:07

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | disposal_request_id | uniqueidentifier | N | PK |  |
| 2 | disposal_request_no | nvarchar(30) | N |  |  |
| 3 | request_date | datetime | N |  |  |
| 4 | request_by | nvarchar(25) | Y |  |  |
| 5 | request_by_name | nvarchar(100) | Y |  |  |
| 6 | expiry_date_from | datetime | Y |  |  |
| 7 | expiry_date_to | datetime | Y |  |  |
| 8 | request_reason | nvarchar(500) | Y |  |  |
| 9 | disposal_date | datetime | Y |  |  |
| 10 | document_status | nvarchar(20) | Y |  |  |
| 11 | is_supervisor_submit | bit | Y |  |  |
| 12 | is_supervisor_submit_status | nvarchar(20) | Y |  |  |
| 13 | is_supervisor_submit_by | nvarchar(25) | Y |  |  |
| 14 | is_supervisor_submit_date | datetime | Y |  |  |
| 15 | is_supervisor_submit_remark | nvarchar(500) | Y |  |  |
| 16 | is_manager_submit | bit | Y |  |  |
| 17 | is_manager_submit_status | nvarchar(20) | Y |  |  |
| 18 | is_manager_submit_by | nvarchar(25) | Y |  |  |
| 19 | is_manager_submit_date | datetime | Y |  |  |
| 20 | is_manager_submit_remark | nvarchar(500) | Y |  |  |
| 21 | collect_status | nvarchar(20) | Y |  |  |
| 22 | collect_by | nvarchar(25) | Y |  |  |
| 23 | collect_date | datetime | Y |  |  |
| 24 | collect_remark | nvarchar(500) | Y |  |  |
| 25 | remark | nvarchar(500) | Y |  |  |
| 26 | is_active | nvarchar(3) | N |  |  |
| 27 | create_by | nvarchar(25) | N |  |  |
| 28 | create_date | datetime | N |  |  |
| 29 | update_by | nvarchar(25) | Y |  |  |
| 30 | update_date | datetime | Y |  |  |
| 31 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_disposal_request | CLUSTERED | PK | disposal_request_id |  | 286/225/88/53 |
| UX_t_inv_disposal_request_no | NONCLUSTERED | UQ | disposal_request_no |  | 0/88/0/14 |
| IX_t_inv_disposal_request_status | NONCLUSTERED |  | document_status,request_date |  | 4/5/0/43 |

Referenced by: `t_inv_disposal_request_detail`(disposal_request_id)

<a id="t_inv_disposal_request_detail"></a>
#### t_inv_disposal_request_detail

Rows: **4** · Size: 216 KB · Created: 2026-09-02 16:14:06 · Modified: 2026-09-02 16:14:07

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | disposal_request_detail_id | uniqueidentifier | N | PK |  |
| 2 | disposal_request_id | uniqueidentifier | N | FK→t_inv_disposal_request.disposal_request_id |  |
| 3 | line_number | int | Y |  |  |
| 4 | reserve_sample_id | uniqueidentifier | N | FK→t_inv_reserve_sample.reserve_sample_id |  |
| 5 | reserve_sample_no | nvarchar(30) | Y |  |  |
| 6 | item_master_id | uniqueidentifier | Y |  |  |
| 7 | item_number | nvarchar(50) | Y |  |  |
| 8 | item_name | nvarchar(255) | Y |  |  |
| 9 | lot_number | nvarchar(50) | Y |  |  |
| 10 | expiry_date | datetime | Y |  |  |
| 11 | location_id | uniqueidentifier | Y |  |  |
| 12 | location_code | nvarchar(30) | Y |  |  |
| 13 | qty_disposal | float | Y |  |  |
| 14 | is_collect | bit | Y |  |  |
| 15 | collect_by | nvarchar(25) | Y |  |  |
| 16 | collect_date | datetime | Y |  |  |
| 17 | collect_remark | nvarchar(500) | Y |  |  |
| 18 | remark | nvarchar(500) | Y |  |  |
| 19 | create_by | nvarchar(25) | N |  |  |
| 20 | create_date | datetime | N |  |  |
| 21 | update_by | nvarchar(25) | Y |  |  |
| 22 | update_date | datetime | Y |  |  |
| 23 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_disposal_request_detail | CLUSTERED | PK | disposal_request_detail_id |  | 25/251/0/20 |
| IX_t_inv_disposal_request_detail_header | NONCLUSTERED |  | disposal_request_id |  | 13/9/0/12 |
| IX_t_inv_disposal_request_detail_sample | NONCLUSTERED |  | reserve_sample_id |  | 0/10/0/12 |

<a id="t_inv_issue_request"></a>
#### t_inv_issue_request

Rows: **9** · Size: 216 KB · Created: 2026-09-02 16:14:06 · Modified: 2026-09-15 15:59:52

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | issue_request_id | uniqueidentifier | N | PK |  |
| 2 | issue_request_no | nvarchar(30) | N |  |  |
| 3 | request_date | datetime | N |  |  |
| 4 | request_by | nvarchar(25) | Y |  |  |
| 5 | request_by_name | nvarchar(100) | Y |  |  |
| 6 | request_division | nvarchar(50) | Y |  |  |
| 7 | request_reason | nvarchar(500) | Y |  |  |
| 8 | receiver_name | nvarchar(100) | Y |  |  |
| 9 | required_date | datetime | Y |  |  |
| 10 | document_status | nvarchar(20) | Y |  |  |
| 11 | is_supervisor_submit | bit | Y |  |  |
| 12 | is_supervisor_submit_status | nvarchar(20) | Y |  |  |
| 13 | is_supervisor_submit_by | nvarchar(25) | Y |  |  |
| 14 | is_supervisor_submit_date | datetime | Y |  |  |
| 15 | is_supervisor_submit_remark | nvarchar(500) | Y |  |  |
| 16 | is_manager_submit | bit | Y |  |  |
| 17 | is_manager_submit_status | nvarchar(20) | Y |  |  |
| 18 | is_manager_submit_by | nvarchar(25) | Y |  |  |
| 19 | is_manager_submit_date | datetime | Y |  |  |
| 20 | is_manager_submit_remark | nvarchar(500) | Y |  |  |
| 21 | confirm_status | nvarchar(20) | Y |  |  |
| 22 | confirm_by | nvarchar(25) | Y |  |  |
| 23 | confirm_date | datetime | Y |  |  |
| 24 | confirm_remark | nvarchar(500) | Y |  |  |
| 25 | remark | nvarchar(500) | Y |  |  |
| 26 | is_active | nvarchar(3) | N |  |  |
| 27 | create_by | nvarchar(25) | N |  |  |
| 28 | create_date | datetime | N |  |  |
| 29 | update_by | nvarchar(25) | Y |  |  |
| 30 | update_date | datetime | Y |  |  |
| 31 | rowversion | timestamp | Y |  |  |
| 32 | pic_user_id | nvarchar(25) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_issue_request | CLUSTERED | PK | issue_request_id |  | 357/313/125/82 |
| UX_t_inv_issue_request_no | NONCLUSTERED | UQ | issue_request_no |  | 0/126/0/22 |
| IX_t_inv_issue_request_status | NONCLUSTERED |  | document_status,request_date |  | 5/11/0/66 |

Referenced by: `t_inv_issue_request_detail`(issue_request_id)

<a id="t_inv_issue_request_detail"></a>
#### t_inv_issue_request_detail

Rows: **12** · Size: 216 KB · Created: 2026-09-02 16:14:06 · Modified: 2026-09-02 16:14:06

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | issue_request_detail_id | uniqueidentifier | N | PK |  |
| 2 | issue_request_id | uniqueidentifier | N | FK→t_inv_issue_request.issue_request_id |  |
| 3 | line_number | int | Y |  |  |
| 4 | reserve_sample_id | uniqueidentifier | N | FK→t_inv_reserve_sample.reserve_sample_id |  |
| 5 | reserve_sample_no | nvarchar(30) | Y |  |  |
| 6 | item_master_id | uniqueidentifier | Y |  |  |
| 7 | item_number | nvarchar(50) | Y |  |  |
| 8 | item_name | nvarchar(255) | Y |  |  |
| 9 | lot_number | nvarchar(50) | Y |  |  |
| 10 | expiry_date | datetime | Y |  |  |
| 11 | location_id | uniqueidentifier | Y |  |  |
| 12 | location_code | nvarchar(30) | Y |  |  |
| 13 | qty_request | float | N |  |  |
| 14 | qty_issue | float | Y |  |  |
| 15 | qty_before | float | Y |  |  |
| 16 | qty_after | float | Y |  |  |
| 17 | is_confirm | bit | Y |  |  |
| 18 | confirm_by | nvarchar(25) | Y |  |  |
| 19 | confirm_date | datetime | Y |  |  |
| 20 | confirm_remark | nvarchar(500) | Y |  |  |
| 21 | is_reprint | bit | Y |  |  |
| 22 | reprint_by | nvarchar(25) | Y |  |  |
| 23 | reprint_date | datetime | Y |  |  |
| 24 | remark | nvarchar(500) | Y |  |  |
| 25 | create_by | nvarchar(25) | N |  |  |
| 26 | create_date | datetime | N |  |  |
| 27 | update_by | nvarchar(25) | Y |  |  |
| 28 | update_date | datetime | Y |  |  |
| 29 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_issue_request_detail | CLUSTERED | PK | issue_request_detail_id |  | 83/314/0/50 |
| IX_t_inv_issue_request_detail_header | NONCLUSTERED |  | issue_request_id |  | 5/23/0/33 |
| IX_t_inv_issue_request_detail_sample | NONCLUSTERED |  | reserve_sample_id |  | 0/19/0/33 |

<a id="t_inv_label_print_log"></a>
#### t_inv_label_print_log

Rows: **5** · Size: 144 KB · Created: 2026-09-02 16:14:07 · Modified: 2026-09-02 16:14:07

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | label_print_log_id | uniqueidentifier | N | PK |  |
| 2 | reserve_sample_id | uniqueidentifier | N | FK→t_inv_reserve_sample.reserve_sample_id |  |
| 3 | reserve_sample_no | nvarchar(30) | Y |  |  |
| 4 | print_type | nvarchar(20) | N |  |  |
| 5 | ref_document_id | uniqueidentifier | Y |  |  |
| 6 | ref_document_no | nvarchar(30) | Y |  |  |
| 7 | qty_on_label | float | Y |  |  |
| 8 | location_code | nvarchar(30) | Y |  |  |
| 9 | group_id | uniqueidentifier | Y |  |  |
| 10 | print_by | nvarchar(25) | Y |  |  |
| 11 | print_date | datetime | Y |  |  |
| 12 | create_by | nvarchar(25) | N |  |  |
| 13 | create_date | datetime | N |  |  |
| 14 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_label_print_log | CLUSTERED | PK | label_print_log_id |  | 12/3/0/13 |
| IX_t_inv_label_print_log_sample | NONCLUSTERED |  | reserve_sample_id,print_date |  | 0/2/0/13 |

<a id="t_inv_location"></a>
#### t_inv_location

Rows: **4** · Size: 216 KB · Created: 2026-09-02 16:14:06 · Modified: 2026-09-02 22:24:17

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | location_id | uniqueidentifier | N | PK |  |
| 2 | location_code | nvarchar(30) | N |  |  |
| 3 | location_name | nvarchar(100) | Y |  |  |
| 4 | location_group_id | uniqueidentifier | Y | FK→t_inv_location_group.location_group_id |  |
| 5 | location_group_code | nvarchar(20) | Y |  |  |
| 6 | wh_master_id | uniqueidentifier | Y |  |  |
| 7 | wh_id | nvarchar(20) | Y |  |  |
| 8 | cabinet_no | nvarchar(20) | Y |  |  |
| 9 | shelf_no | nvarchar(20) | Y |  |  |
| 10 | slot_no | nvarchar(20) | Y |  |  |
| 11 | location_status | nvarchar(20) | Y |  |  |
| 12 | display_sequence | int | Y |  |  |
| 13 | remark | nvarchar(255) | Y |  |  |
| 14 | is_active | nvarchar(3) | N |  |  |
| 15 | create_by | nvarchar(25) | N |  |  |
| 16 | create_date | datetime | N |  |  |
| 17 | update_by | nvarchar(25) | Y |  |  |
| 18 | update_date | datetime | Y |  |  |
| 19 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_location | CLUSTERED | PK | location_id |  | 133/61/42/35 |
| UX_t_inv_location_code | NONCLUSTERED | UQ | location_code |  | 8/42/0/8 |
| IX_t_inv_location_group_status | NONCLUSTERED |  | location_group_id,location_status |  | 0/28/0/28 |

Referenced by: `t_inv_reserve_pack`(location_id), `t_inv_reserve_sample`(location_id)

<a id="t_inv_location_group"></a>
#### t_inv_location_group

Rows: **1** · Size: 144 KB · Created: 2026-09-02 16:14:06 · Modified: 2026-09-02 22:24:17

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | location_group_id | uniqueidentifier | N | PK |  |
| 2 | location_group_code | nvarchar(20) | N |  |  |
| 3 | location_group_name | nvarchar(100) | Y |  |  |
| 4 | description | nvarchar(255) | Y |  |  |
| 5 | is_active | nvarchar(3) | N |  |  |
| 6 | create_by | nvarchar(25) | N |  |  |
| 7 | create_date | datetime | N |  |  |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_location_group | CLUSTERED | PK | location_group_id |  | 20/3/88/4 |
| UX_t_inv_location_group_code | NONCLUSTERED | UQ | location_group_code |  | 3/95/0/4 |

Referenced by: `t_inv_location_group_item`(location_group_id), `t_inv_location`(location_group_id), `t_inv_reserve_pack`(location_group_id)

<a id="t_inv_location_group_item"></a>
#### t_inv_location_group_item

Rows: **2** · Size: 144 KB · Created: 2026-09-02 16:14:06 · Modified: 2026-09-02 16:14:06

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | location_group_item_id | uniqueidentifier | N | PK |  |
| 2 | location_group_id | uniqueidentifier | N | FK→t_inv_location_group.location_group_id |  |
| 3 | location_group_code | nvarchar(20) | Y |  |  |
| 4 | module_code | nvarchar(10) | Y |  |  |
| 5 | item_master_id | uniqueidentifier | N |  |  |
| 6 | item_number | nvarchar(50) | Y |  |  |
| 7 | item_code | nvarchar(50) | Y |  |  |
| 8 | item_name | nvarchar(255) | Y |  |  |
| 9 | is_active | nvarchar(3) | N |  |  |
| 10 | create_by | nvarchar(25) | N |  |  |
| 11 | create_date | datetime | N |  |  |
| 12 | update_by | nvarchar(25) | Y |  |  |
| 13 | update_date | datetime | Y |  |  |
| 14 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_location_group_item | CLUSTERED | PK | location_group_item_id |  | 1/162/0/2 |
| UX_t_inv_location_group_item | NONCLUSTERED | UQ | location_group_id,item_master_id,module_code |  | 2/8/0/2 |

<a id="t_inv_reserve_pack"></a>
#### t_inv_reserve_pack

Rows: **7** · Size: 288 KB · Created: 2026-09-02 22:24:17 · Modified: 2026-09-16 15:46:41

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | pack_id | uniqueidentifier | N | PK |  |
| 2 | pack_no | nvarchar(30) | N |  |  |
| 3 | location_group_id | uniqueidentifier | Y | FK→t_inv_location_group.location_group_id |  |
| 4 | location_group_code | nvarchar(20) | Y |  |  |
| 5 | location_id | uniqueidentifier | Y | FK→t_inv_location.location_id |  |
| 6 | location_code | nvarchar(30) | Y |  |  |
| 7 | receive_date | datetime | Y |  |  |
| 8 | item_count | int | Y |  |  |
| 9 | pack_status | nvarchar(20) | Y |  |  |
| 10 | store_status | nvarchar(20) | Y |  |  |
| 11 | store_by | nvarchar(25) | Y |  |  |
| 12 | store_date | datetime | Y |  |  |
| 13 | store_remark | nvarchar(500) | Y |  |  |
| 14 | print_count | int | Y |  |  |
| 15 | last_print_by | nvarchar(25) | Y |  |  |
| 16 | last_print_date | datetime | Y |  |  |
| 17 | remark | nvarchar(500) | Y |  |  |
| 18 | is_active | nvarchar(3) | N |  |  |
| 19 | create_by | nvarchar(25) | N |  |  |
| 20 | create_date | datetime | N |  |  |
| 21 | update_by | nvarchar(25) | Y |  |  |
| 22 | update_date | datetime | Y |  |  |
| 23 | rowversion | timestamp | Y |  |  |
| 24 | return_required_date | datetime | Y |  |  |
| 25 | pack_date | date | Y |  |  |
| 26 | pack_qty | float | Y |  |  |
| 27 | pack_uom | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_reserve_pack | CLUSTERED | PK | pack_id |  | 298/219/113/56 |
| UX_t_inv_reserve_pack_no | NONCLUSTERED | UQ | pack_no |  | 0/112/0/12 |
| UX_t_inv_reserve_pack_location | NONCLUSTERED | UQ | location_id WHERE ([location_id] IS NOT NULL) |  | 2/1/0/24 |
| IX_t_inv_reserve_pack_status | NONCLUSTERED |  | pack_status,receive_date |  | 0/6/0/39 |

Referenced by: `t_inv_reserve_sample`(pack_id)

<a id="t_inv_reserve_sample"></a>
#### t_inv_reserve_sample

Rows: **12** · Size: 432 KB · Created: 2026-09-02 16:14:06 · Modified: 2026-10-27 12:44:40

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | reserve_sample_id | uniqueidentifier | N | PK |  |
| 2 | reserve_sample_no | nvarchar(30) | Y |  |  |
| 3 | module_code | nvarchar(10) | N |  |  |
| 4 | source_scan_id | uniqueidentifier | N |  |  |
| 5 | source_receive_id | uniqueidentifier | Y |  |  |
| 6 | item_master_id | uniqueidentifier | Y |  |  |
| 7 | item_number | nvarchar(50) | Y |  |  |
| 8 | item_code | nvarchar(50) | Y |  |  |
| 9 | item_name | nvarchar(255) | Y |  |  |
| 10 | supplier_id | uniqueidentifier | Y |  |  |
| 11 | supplier_code | nvarchar(50) | Y |  |  |
| 12 | supplier_name | nvarchar(255) | Y |  |  |
| 13 | wh_master_id | uniqueidentifier | Y |  |  |
| 14 | wh_id | nvarchar(20) | Y |  |  |
| 15 | lot_number | nvarchar(50) | Y |  |  |
| 16 | expiry_date | datetime | Y |  |  |
| 17 | expiry_date_text | nvarchar(50) | Y |  |  |
| 18 | mfg_date | datetime | Y |  |  |
| 19 | receive_date | datetime | Y |  |  |
| 20 | reserve_name | nvarchar(50) | Y |  |  |
| 21 | reserve_unit | nvarchar(50) | Y |  |  |
| 22 | qty_receive | float | Y |  |  |
| 23 | qty_issue | float | Y |  |  |
| 24 | qty_balance | float | Y |  |  |
| 25 | location_id | uniqueidentifier | Y | FK→t_inv_location.location_id |  |
| 26 | location_code | nvarchar(30) | Y |  |  |
| 27 | pack_no | nvarchar(30) | Y |  |  |
| 28 | sample_status | nvarchar(20) | Y |  |  |
| 29 | store_status | nvarchar(20) | Y |  |  |
| 30 | store_by | nvarchar(25) | Y |  |  |
| 31 | store_date | datetime | Y |  |  |
| 32 | store_remark | nvarchar(500) | Y |  |  |
| 33 | destroy_date | datetime | Y |  |  |
| 34 | print_count | int | Y |  |  |
| 35 | last_print_by | nvarchar(25) | Y |  |  |
| 36 | last_print_date | datetime | Y |  |  |
| 37 | remark | nvarchar(500) | Y |  |  |
| 38 | is_active | nvarchar(3) | N |  |  |
| 39 | create_by | nvarchar(25) | N |  |  |
| 40 | create_date | datetime | N |  |  |
| 41 | update_by | nvarchar(25) | Y |  |  |
| 42 | update_date | datetime | Y |  |  |
| 43 | rowversion | timestamp | Y |  |  |
| 44 | pack_id | uniqueidentifier | Y | FK→t_inv_reserve_pack.pack_id |  |
| 45 | pack_date | date | Y |  |  |
| 46 | pouch_count | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_reserve_sample | CLUSTERED | PK | reserve_sample_id |  | 504/550/10/98 |
| UX_t_inv_reserve_sample_source | NONCLUSTERED | UQ | module_code,source_scan_id |  | 1/0/0/11 |
| IX_t_inv_reserve_sample_expiry | NONCLUSTERED |  | expiry_date,sample_status |  | 2/6/0/70 |
| IX_t_inv_reserve_sample_location | NONCLUSTERED |  | location_id |  | 0/0/0/37 |
| IX_t_inv_reserve_sample_item | NONCLUSTERED |  | item_master_id,lot_number |  | 2/7/0/11 |
| IX_t_inv_reserve_sample_pack | NONCLUSTERED |  | pack_id |  | 62/3/0/39 |

Referenced by: `t_inv_disposal_request_detail`(reserve_sample_id), `t_inv_issue_request_detail`(reserve_sample_id), `t_inv_label_print_log`(reserve_sample_id), `t_inv_transaction`(reserve_sample_id)

Check constraints: `CK_t_inv_reserve_sample_pouch_count` ([pouch_count] IS NULL OR [pouch_count]>(0))

<a id="t_inv_running_document"></a>
#### t_inv_running_document

Rows: **6** · Size: 144 KB · Created: 2026-09-02 16:14:07 · Modified: 2026-09-02 16:14:07

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_id | uniqueidentifier | N | PK |  |
| 2 | document_type | nvarchar(20) | N |  |  |
| 3 | prefix | nvarchar(10) | Y |  |  |
| 4 | suffix | nvarchar(10) | Y |  |  |
| 5 | year | nvarchar(4) | Y |  |  |
| 6 | month | nvarchar(2) | Y |  |  |
| 7 | running_value | int | N |  |  |
| 8 | is_active | nvarchar(3) | N |  |  |
| 9 | create_by | nvarchar(25) | N |  |  |
| 10 | create_date | datetime | N |  |  |
| 11 | update_by | nvarchar(25) | Y |  |  |
| 12 | update_date | datetime | Y |  |  |
| 13 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_running_document | CLUSTERED | PK | running_id |  | 52/0/32/40 |
| UX_t_inv_running_document | NONCLUSTERED | UQ | document_type,year,month |  | 40/0/0/20 |

<a id="t_inv_transaction"></a>
#### t_inv_transaction

Rows: **62** · Size: 144 KB · Created: 2026-09-02 16:14:06 · Modified: 2026-09-02 23:12:09

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | reserve_transaction_id | uniqueidentifier | N | PK |  |
| 2 | reserve_sample_id | uniqueidentifier | Y | FK→t_inv_reserve_sample.reserve_sample_id |  |
| 3 | reserve_sample_no | nvarchar(30) | Y |  |  |
| 4 | tran_type | nvarchar(20) | N |  |  |
| 5 | log_type | nvarchar(50) | Y |  |  |
| 6 | ref_document_id | uniqueidentifier | Y |  |  |
| 7 | ref_document_no | nvarchar(30) | Y |  |  |
| 8 | qty_before | float | Y |  |  |
| 9 | qty_change | float | Y |  |  |
| 10 | qty_after | float | Y |  |  |
| 11 | location_id_from | uniqueidentifier | Y |  |  |
| 12 | location_code_from | nvarchar(30) | Y |  |  |
| 13 | location_id_to | uniqueidentifier | Y |  |  |
| 14 | location_code_to | nvarchar(30) | Y |  |  |
| 15 | status | nvarchar(20) | Y |  |  |
| 16 | remark | nvarchar(500) | Y |  |  |
| 17 | transaction_by | nvarchar(25) | Y |  |  |
| 18 | transaction_date | datetime | Y |  |  |
| 19 | create_by | nvarchar(25) | N |  |  |
| 20 | create_date | datetime | N |  |  |
| 21 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_inv_transaction | CLUSTERED | PK | reserve_transaction_id |  | 75/55/0/83 |
| IX_t_inv_transaction_sample | NONCLUSTERED |  | reserve_sample_id,transaction_date |  | 2/13/0/83 |

### Module: LIMS - Bulk/IP lab results

<a id="t_lims_bulk_lab_chemical_brix"></a>
#### t_lims_bulk_lab_chemical_brix

Rows: **0** · Size: 0 KB · Created: 2022-11-24 10:39:02 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | brix_percent_value | float | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_brix | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_chemical_dry_basis"></a>
#### t_lims_bulk_lab_chemical_dry_basis

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:23:44 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | db_receiver_no | nvarchar(50) | Y |  |  |
| 12 | db_receiver_weight | float | Y |  |  |
| 13 | db_receiver_weight_before | float | Y |  |  |
| 14 | db_receiver_weight_after | float | Y |  |  |
| 15 | db_percent_value | float | Y |  |  |
| 16 | db_dry_basis | float | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_dry_basis | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_chemical_fat"></a>
#### t_lims_bulk_lab_chemical_fat

Rows: **893** · Size: 392 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | fat_receiver_no | nvarchar(50) | Y |  |  |
| 12 | fat_receiver_weight | float | Y |  |  |
| 13 | fat_receiver_weight_before | float | Y |  |  |
| 14 | fat_receiver_weight_after | float | Y |  |  |
| 15 | fat_percent_value | float | Y |  |  |
| 16 | fat_beaker_no | nvarchar(50) | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_fat | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_chemical_islb"></a>
#### t_lims_bulk_lab_chemical_islb

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | islb_crusible_no | nvarchar(50) | Y |  |  |
| 12 | islb_sample_weight | float | Y |  |  |
| 13 | islb_weight_before | float | Y |  |  |
| 14 | islb_weight_after | float | Y |  |  |
| 15 | islb_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_islb | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_chemical_kf"></a>
#### t_lims_bulk_lab_chemical_kf

Rows: **183** · Size: 200 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | kf_weight_1 | float | Y |  |  |
| 12 | kf_weight_2 | float | Y |  |  |
| 13 | kf_h2o_1 | float | Y |  |  |
| 14 | kf_h2o_2 | float | Y |  |  |
| 15 | kf_h2o_avg | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_kf | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_chemical_lod"></a>
#### t_lims_bulk_lab_chemical_lod

Rows: **12,377** · Size: 4,040 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | lod_receiver_no | nvarchar(50) | Y |  |  |
| 12 | lod_receiver_weight | float | Y |  |  |
| 13 | lod_receiver_weight_before | float | Y |  |  |
| 14 | lod_receiver_weight_after | float | Y |  |  |
| 15 | lod_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical | CLUSTERED | PK | chemical_bulk_lab_id |  | 8/27/0/11 |

<a id="t_lims_bulk_lab_chemical_moisture"></a>
#### t_lims_bulk_lab_chemical_moisture

Rows: **0** · Size: 0 KB · Created: 2026-09-01 15:04:08 · Modified: 2026-09-01 15:04:08

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | lod_receiver_no | nvarchar(50) | Y |  |  |
| 12 | lod_receiver_weight | float | Y |  |  |
| 13 | lod_receiver_weight_before | float | Y |  |  |
| 14 | lod_receiver_weight_after | float | Y |  |  |
| 15 | lod_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_moisture | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/35/0/11 |

<a id="t_lims_bulk_lab_chemical_msg"></a>
#### t_lims_bulk_lab_chemical_msg

Rows: **11,426** · Size: 3,592 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | msg_sample | float | Y |  |  |
| 12 | msg_dilution | float | Y |  |  |
| 13 | msg_value_1 | float | Y |  |  |
| 14 | msg_value_2 | float | Y |  |  |
| 15 | msg_value_avg | float | Y |  |  |
| 16 | msg_percent_value | float | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_msg | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/19/0/3 |

<a id="t_lims_bulk_lab_chemical_nacl"></a>
#### t_lims_bulk_lab_chemical_nacl

Rows: **1,169** · Size: 584 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | mfg_date | date | Y |  |  |
| 12 | code | nvarchar(50) | Y |  |  |
| 13 | nacl_sample | float | Y |  |  |
| 14 | nacl_dilution_vf | float | Y |  |  |
| 15 | nacl_dilution_pp | float | Y |  |  |
| 16 | nacl_agno3 | float | Y |  |  |
| 17 | nacl_percent_value | float | Y |  |  |
| 18 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 19 | nacl_concentration | float | Y |  |  |
| 20 | nacl_electrode | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_nacl | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/20/0/3 |

<a id="t_lims_bulk_lab_chemical_ntg"></a>
#### t_lims_bulk_lab_chemical_ntg

Rows: **126** · Size: 200 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ntg_sample | float | Y |  |  |
| 12 | ntg_normality_h2so4 | float | Y |  |  |
| 13 | ntg_blank | float | Y |  |  |
| 14 | ntg_h2so4 | float | Y |  |  |
| 15 | ntg_percent_value | float | Y |  |  |
| 16 | ntg_ppm_value | float | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_ntg | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_chemical_ph"></a>
#### t_lims_bulk_lab_chemical_ph

Rows: **492** · Size: 264 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ph_value_1 | float | Y |  |  |
| 12 | ph_value_2 | float | Y |  |  |
| 13 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 14 | temp_value_1 | float | Y |  |  |
| 15 | temp_value_2 | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_ph | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/20/0/3 |

<a id="t_lims_bulk_lab_chemical_pt"></a>
#### t_lims_bulk_lab_chemical_pt

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | pt_sample | float | Y |  |  |
| 12 | pt_normality_h2so4 | float | Y |  |  |
| 13 | pt_blank | float | Y |  |  |
| 14 | pt_h2so4 | float | Y |  |  |
| 15 | pt_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_pt | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_chemical_pt_ingredients"></a>
#### t_lims_bulk_lab_chemical_pt_ingredients

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | pti_sample | float | Y |  |  |
| 12 | pti_normality_h2so4 | float | Y |  |  |
| 13 | pti_blank | float | Y |  |  |
| 14 | pti_h2so4 | float | Y |  |  |
| 15 | pti_percent_value | float | Y |  |  |
| 16 | pti_dry_basis | float | Y |  |  |
| 17 | pti_ingredients | float | Y |  |  |
| 18 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_pt_ingredients | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_chemical_sd"></a>
#### t_lims_bulk_lab_chemical_sd

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | sd_sample | float | Y |  |  |
| 12 | sd_dilution | float | Y |  |  |
| 13 | sd_concentration | float | Y |  |  |
| 14 | sd_hcl | float | Y |  |  |
| 15 | sd_percent_na2co3 | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_sd | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_chemical_tsugar"></a>
#### t_lims_bulk_lab_chemical_tsugar

Rows: **15** · Size: 72 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | tsugar_temperature_before | float | Y |  |  |
| 12 | tsugar_temperature_after | float | Y |  |  |
| 13 | tsugar_sample | float | Y |  |  |
| 14 | tsugar_dilution | float | Y |  |  |
| 15 | tsugar_na2s2o3 | float | Y |  |  |
| 16 | tsugar_blank | float | Y |  |  |
| 17 | tsugar_mg_glucose | float | Y |  |  |
| 18 | tsugar_percent_value | float | Y |  |  |
| 19 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 20 | tsugar_dilution_2 | float | Y |  |  |
| 21 | tsugar_ml_tested_1 | float | Y |  |  |
| 22 | tsugar_ml_tested_2 | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_chemical_tsugar | CLUSTERED | PK | chemical_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_bacillus"></a>
#### t_lims_bulk_lab_microbio_bacillus

Rows: **12,266** · Size: 4,424 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | bcl_myp_colony_count_1 | float | Y |  |  |
| 12 | bcl_myp_colony_count_2 | float | Y |  |  |
| 13 | bcl_myp_use_colony_count_1 | float | Y |  |  |
| 14 | bcl_myp_use_colony_count_2 | float | Y |  |  |
| 15 | bcl_tsba_colony_count_1 | float | Y |  |  |
| 16 | bcl_tsba_colony_count_2 | float | Y |  |  |
| 17 | bcl_calculate_value_1 | float | Y |  |  |
| 18 | bcl_calculate_value_2 | float | Y |  |  |
| 19 | bcl_dilution | float | Y |  |  |
| 20 | bcl_interprete_value | nvarchar(20) | Y |  |  |
| 21 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_bacillus | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/19/0/3 |

<a id="t_lims_bulk_lab_microbio_c_perfringens_cfu"></a>
#### t_lims_bulk_lab_microbio_c_perfringens_cfu

Rows: **1,532** · Size: 776 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | cpfgc_colony_count_1 | float | Y |  |  |
| 12 | cpfgc_colony_count_2 | float | Y |  |  |
| 13 | cpfgc_dilution | float | Y |  |  |
| 14 | cpfgc_calculate_value | float | Y |  |  |
| 15 | cpfgc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 17 | cpfgc_colony_choose_1 | float | Y |  |  |
| 18 | cpfgc_colony_choose_2 | float | Y |  |  |
| 19 | cpfgc_colony_use_1 | float | Y |  |  |
| 20 | cpfgc_colony_use_2 | float | Y |  |  |
| 21 | cpfgc_calculate_value_1 | float | Y |  |  |
| 22 | cpfgc_calculate_value_2 | float | Y |  |  |
| 23 | cpfgc_sample | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_c_perfringens_cfu | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_c_perfringens_nd"></a>
#### t_lims_bulk_lab_microbio_c_perfringens_nd

Rows: **4,579** · Size: 1,480 KB · Created: 2022-11-24 11:32:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | cpfgn_colony_count_1 | float | Y |  |  |
| 12 | cpfgn_colony_count_2 | float | Y |  |  |
| 13 | cpfgn_dilution | float | Y |  |  |
| 14 | cpfgn_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_c_perfringens_nd | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_coliform_cfu"></a>
#### t_lims_bulk_lab_microbio_coliform_cfu

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | clfc_colony_count_1 | float | Y |  |  |
| 12 | clfc_colony_count_2 | float | Y |  |  |
| 13 | clfc_dilution | float | Y |  |  |
| 14 | clfc_calculate_value | float | Y |  |  |
| 15 | clfc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_coliform_cfu | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_coliform_mpn"></a>
#### t_lims_bulk_lab_microbio_coliform_mpn

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | clfm_positive_tube_1 | float | Y |  |  |
| 12 | clfm_positive_tube_2 | float | Y |  |  |
| 13 | clfm_positive_tube_3 | float | Y |  |  |
| 14 | clfm_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_coliform_mpn | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_coliform_nd"></a>
#### t_lims_bulk_lab_microbio_coliform_nd

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | clfn_colony_count_1 | float | Y |  |  |
| 12 | clfn_colony_count_2 | float | Y |  |  |
| 13 | clfn_dilution | float | Y |  |  |
| 14 | clfn_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_coliform_nd | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_ecoli_cfu"></a>
#### t_lims_bulk_lab_microbio_ecoli_cfu

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | eclc_colony_count_1 | float | Y |  |  |
| 12 | eclc_colony_count_2 | float | Y |  |  |
| 13 | eclc_dilution | float | Y |  |  |
| 14 | eclc_calculate_value | float | Y |  |  |
| 15 | eclc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_ecoli_cfu | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_ecoli_mpn"></a>
#### t_lims_bulk_lab_microbio_ecoli_mpn

Rows: **12,266** · Size: 3,464 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | eclm_positive_tube_1 | float | Y |  |  |
| 12 | eclm_positive_tube_2 | float | Y |  |  |
| 13 | eclm_positive_tube_3 | float | Y |  |  |
| 14 | eclm_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_ecoli_mpn | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_ecoli_nd"></a>
#### t_lims_bulk_lab_microbio_ecoli_nd

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ecln_colony_count_1 | float | Y |  |  |
| 12 | ecln_colony_count_2 | float | Y |  |  |
| 13 | ecln_dilution | float | Y |  |  |
| 14 | ecln_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_ecoli_nd | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_mold"></a>
#### t_lims_bulk_lab_microbio_mold

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | m_colony_count_1 | float | Y |  |  |
| 12 | m_colony_count_2 | float | Y |  |  |
| 13 | m_dilution | float | Y |  |  |
| 14 | m_calculate_value | float | Y |  |  |
| 15 | m_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_mold | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/19/0/3 |

<a id="t_lims_bulk_lab_microbio_mpn_standard"></a>
#### t_lims_bulk_lab_microbio_mpn_standard

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | mpn_id | uniqueidentifier | N | PK |  |
| 2 | pt1 | float | N |  |  |
| 3 | pt2 | float | N |  |  |
| 4 | pt3 | float | N |  |  |
| 5 | mpn | nvarchar(10) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_mpn_standard | CLUSTERED | PK | mpn_id |  | 0/0/0/0 |

<a id="t_lims_bulk_lab_microbio_s_aureus_cfu"></a>
#### t_lims_bulk_lab_microbio_s_aureus_cfu

Rows: **5,547** · Size: 1,800 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | sac_colony_count_1 | float | Y |  |  |
| 12 | sac_colony_count_2 | float | Y |  |  |
| 13 | sac_dilution | float | Y |  |  |
| 14 | sac_calculate_value | float | Y |  |  |
| 15 | sac_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 17 | sac_volume | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_s_aureus_cfu | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_s_aureus_nd"></a>
#### t_lims_bulk_lab_microbio_s_aureus_nd

Rows: **562** · Size: 264 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | san_colony_count_1 | float | Y |  |  |
| 12 | san_colony_count_2 | float | Y |  |  |
| 13 | san_dilution | float | Y |  |  |
| 14 | san_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_s_aureus_nd | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_salmonella"></a>
#### t_lims_bulk_lab_microbio_salmonella

Rows: **6,107** · Size: 1,736 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | smnl_interprete_value | nvarchar(20) | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_salmonella | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_tpc"></a>
#### t_lims_bulk_lab_microbio_tpc

Rows: **12,266** · Size: 3,784 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | tpc_colony_count_1 | float | Y |  |  |
| 12 | tpc_colony_count_2 | float | Y |  |  |
| 13 | tpc_dilution | float | Y |  |  |
| 14 | tpc_calculate_value | float | Y |  |  |
| 15 | tpc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_tpc | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/21/0/3 |

<a id="t_lims_bulk_lab_microbio_tpc_swab"></a>
#### t_lims_bulk_lab_microbio_tpc_swab

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | tpcs_colony_count_1 | float | Y |  |  |
| 12 | tpcs_colony_count_2 | float | Y |  |  |
| 13 | tpcs_volume | float | Y |  |  |
| 14 | tpcs_dilution | float | Y |  |  |
| 15 | tpcs_calculate_value | float | Y |  |  |
| 16 | tpcs_interprete_value | nvarchar(20) | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_tpc_swab | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_yeast"></a>
#### t_lims_bulk_lab_microbio_yeast

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | y_colony_count_1 | float | Y |  |  |
| 12 | y_colony_count_2 | float | Y |  |  |
| 13 | y_dilution | float | Y |  |  |
| 14 | y_calculate_value | float | Y |  |  |
| 15 | y_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_yeast | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_microbio_yeast_mold"></a>
#### t_lims_bulk_lab_microbio_yeast_mold

Rows: **12,264** · Size: 3,656 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ym_colony_count_1 | float | Y |  |  |
| 12 | ym_colony_count_2 | float | Y |  |  |
| 13 | ym_dilution | float | Y |  |  |
| 14 | ym_calculate_value | float | Y |  |  |
| 15 | ym_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_microbio_yeast_mold | CLUSTERED | PK | microbio_bulk_lab_id |  | 0/18/0/3 |

<a id="t_lims_bulk_lab_sensory"></a>
#### t_lims_bulk_lab_sensory

Rows: **66,395** · Size: 28,616 KB · Created: 2022-11-24 11:40:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_sensory | CLUSTERED | PK | sensory_bulk_lab_id |  | 0/23/0/3 |

<a id="t_lims_bulk_lab_sensory_appearance"></a>
#### t_lims_bulk_lab_sensory_appearance

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:40:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_sensory_appearance | CLUSTERED | PK | sensory_bulk_lab_id |  | 0/17/0/3 |

<a id="t_lims_bulk_lab_sensory_checklist"></a>
#### t_lims_bulk_lab_sensory_checklist

Rows: **51** · Size: 72 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_bulk_checklist_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_rm_code | nvarchar(50) | Y |  |  |
| 3 | inspection_appearance_dry | bit | Y |  |  |
| 4 | inspection_appearance_moist | bit | Y |  |  |
| 5 | inspection_color_weaker | bit | Y |  |  |
| 6 | inspection_color_darker | bit | Y |  |  |
| 7 | inspection_odour_weaker | bit | Y |  |  |
| 8 | inspection_odour_darker | bit | Y |  |  |
| 9 | inspection_taste_weaker | bit | Y |  |  |
| 10 | inspection_taste_darker | bit | Y |  |  |
| 11 | solution_appearance_liquid | bit | Y |  |  |
| 12 | solution_appearance_concentrated | bit | Y |  |  |
| 13 | solution_color_weaker | bit | Y |  |  |
| 14 | solution_color_darker | bit | Y |  |  |
| 15 | solution_odour_weaker | bit | Y |  |  |
| 16 | solution_odour_darker | bit | Y |  |  |
| 17 | solution_taste_weaker | bit | Y |  |  |
| 18 | solution_taste_darker | bit | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_sensory_checklist | CLUSTERED | PK | sensory_bulk_checklist_id |  | 0/0/0/0 |

<a id="t_lims_bulk_lab_sensory_color"></a>
#### t_lims_bulk_lab_sensory_color

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_result_value | nvarchar(20) | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_sensory_color | CLUSTERED | PK | sensory_bulk_lab_id |  | 0/17/0/3 |

<a id="t_lims_bulk_lab_sensory_color_a"></a>
#### t_lims_bulk_lab_sensory_color_a

Rows: **703** · Size: 328 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_a_value_1 | float | Y |  |  |
| 12 | color_a_value_2 | float | Y |  |  |
| 13 | color_a_value_avg | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_sensory_color_a | CLUSTERED | PK | sensory_bulk_lab_id |  | 0/17/0/3 |

<a id="t_lims_bulk_lab_sensory_color_b"></a>
#### t_lims_bulk_lab_sensory_color_b

Rows: **482** · Size: 200 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_b_value_1 | float | Y |  |  |
| 12 | color_b_value_2 | float | Y |  |  |
| 13 | color_b_value_avg | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_sensory_color_b | CLUSTERED | PK | sensory_bulk_lab_id |  | 0/17/0/3 |

<a id="t_lims_bulk_lab_sensory_color_l"></a>
#### t_lims_bulk_lab_sensory_color_l

Rows: **679** · Size: 328 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_l_value_1 | float | Y |  |  |
| 12 | color_l_value_2 | float | Y |  |  |
| 13 | color_l_value_avg | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_sensory_color_l | CLUSTERED | PK | sensory_bulk_lab_id |  | 0/17/0/3 |

<a id="t_lims_bulk_lab_sensory_flavor"></a>
#### t_lims_bulk_lab_sensory_flavor

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_sensory_flavor | CLUSTERED | PK | sensory_bulk_lab_id |  | 0/17/0/3 |

<a id="t_lims_bulk_lab_sensory_odour"></a>
#### t_lims_bulk_lab_sensory_odour

Rows: **0** · Size: 0 KB · Created: 2022-11-24 11:32:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_bulk_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_bulk_lab_sensory_odour | CLUSTERED | PK | sensory_bulk_lab_id |  | 0/17/0/3 |

### Module: LIMS - COA

<a id="t_lims_coa"></a>
#### t_lims_coa

Rows: **1,383** · Size: 840 KB · Created: 2023-02-10 09:41:21 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | coa_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_master_id | uniqueidentifier | Y | FK→t_wms_wh.wh_master_id |  |
| 3 | wh_id | nvarchar(40) | Y |  |  |
| 4 | wh_item_master_id | uniqueidentifier | Y | FK→t_wms_wh_item.wh_item_master_id | DEFAULT (newid()); Identifier. (GUID) |
| 5 | item_master_id | uniqueidentifier | Y |  |  |
| 6 | item_number | nvarchar(50) | Y |  |  |
| 7 | line | nvarchar(25) | Y |  |  |
| 8 | qty_received | float | Y |  |  |
| 9 | lot_number | nvarchar(50) | Y |  |  |
| 10 | expiry_date | nvarchar(8) | Y |  |  |
| 11 | mfg_date | date | Y |  |  |
| 12 | issue_date | date | Y |  |  |
| 13 | packing_size | nvarchar(50) | Y |  |  |
| 14 | submit_status | nvarchar(25) | Y |  |  |
| 15 | submit_date | datetime | Y |  | DEFAULT (getdate()) |
| 16 | submit_by | nvarchar(25) | Y |  |  |
| 17 | supervisor_approve_status | nvarchar(25) | Y |  |  |
| 18 | supervisor_approve_date | datetime | Y |  | DEFAULT (getdate()) |
| 19 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 20 | qmr_approve_status | nvarchar(25) | Y |  |  |
| 21 | qmr_approve_date | datetime | Y |  | DEFAULT (getdate()) |
| 22 | qmr_approve_by | nvarchar(25) | Y |  |  |
| 23 | remark | nvarchar(500) | Y |  |  |
| 24 | ref_qaqc_scan_bulk_id | uniqueidentifier | Y |  |  |
| 25 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 26 | create_by | nvarchar(25) | N |  |  |
| 27 | update_date | datetime | Y |  | DEFAULT (getdate()) |
| 28 | update_by | nvarchar(25) | Y |  |  |
| 29 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 30 | coa_format | nvarchar(250) | Y |  |  |
| 31 | item_category | nvarchar(50) | Y |  |  |
| 32 | invoice_no | nvarchar(50) | Y |  |  |
| 33 | manual_packing_date | date | Y |  |  |
| 34 | manual_expiry_date | date | Y |  |  |
| 35 | email_receive_date | date | Y |  |  |
| 36 | uom | nvarchar(25) | Y |  | DEFAULT (N'kg.') |
| 37 | is_convert_quantity | bit | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_coa | CLUSTERED | PK | coa_id |  | 44/24/0/1 |

Referenced by: `t_lims_coa_additional_list`(coa_id)

<a id="t_lims_coa_additional_list"></a>
#### t_lims_coa_additional_list

Rows: **3,124** · Size: 904 KB · Created: 2023-05-14 18:12:13 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | coa_additional_list_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | coa_id | uniqueidentifier | N | FK→t_lims_coa.coa_id |  |
| 3 | manage_coa_additional_id | uniqueidentifier | N | FK→t_lims_manage_coa_additional.manage_coa_additional_id |  |
| 4 | result | nvarchar(50) | Y |  |  |
| 5 | remark | nvarchar(500) | Y |  |  |
| 6 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | standard_result | nvarchar(50) | Y |  |  |
| 11 | standard_result_between | nvarchar(50) | Y |  |  |
| 12 | prefix_limit | nvarchar(50) | Y |  |  |
| 13 | test_unit | nvarchar(50) | Y |  |  |
| 14 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 15 | expiry_date | date | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_coa_additional_list | CLUSTERED | PK | coa_additional_list_id |  | 0/0/0/0 |

<a id="t_lims_coa_additional_master"></a>
#### t_lims_coa_additional_master

Rows: **178** · Size: 72 KB · Created: 2024-10-17 13:10:12 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | coa_additional_master_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | manage_coa_additional_id | uniqueidentifier | N | FK→t_lims_manage_coa_additional.manage_coa_additional_id |  |
| 3 | result | nvarchar(50) | Y |  |  |
| 4 | remark | nvarchar(500) | Y |  |  |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | standard_result | nvarchar(50) | Y |  |  |
| 10 | standard_result_between | nvarchar(50) | Y |  |  |
| 11 | prefix_limit | nvarchar(50) | Y |  |  |
| 12 | test_unit | nvarchar(50) | Y |  |  |
| 13 | expiry_date | date | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_coa_additional_master | CLUSTERED | PK | coa_additional_master_id |  | 0/0/0/0 |

<a id="t_lims_coa_mapping_item"></a>
#### t_lims_coa_mapping_item

Rows: **69** · Size: 200 KB · Created: 2023-02-14 13:41:08 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | coa_mapping_item_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_rm_id | uniqueidentifier | N | FK→t_wms_item_rm.item_rm_id | DEFAULT (newid()) |
| 3 | coa_display_name | nvarchar(200) | Y |  |  |
| 4 | coa_format | nvarchar(200) | Y |  |  |
| 5 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 6 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_coa_mapping_item | CLUSTERED | PK | coa_mapping_item_id |  | 0/34/0/0 |

<a id="t_lims_coa_parameter"></a>
#### t_lims_coa_parameter

Rows: **133** · Size: 72 KB · Created: 2026-07-14 10:19:40 · Modified: 2026-07-14 10:21:35

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | coa_parameter_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | coa_parameter_name | nvarchar(100) | Y |  |  |
| 3 | coa_parameter_description | nvarchar(200) | Y |  |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM'); User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_coa_parameter | CLUSTERED | PK | coa_parameter_id |  | 94/68/0/9 |

Referenced by: `t_lims_manage_coa_parameter`(coa_parameter_id)

<a id="t_lims_coa_parameter_mapping"></a>
#### t_lims_coa_parameter_mapping

Rows: **67** · Size: 72 KB · Created: 2026-08-14 09:55:39 · Modified: 2026-08-14 09:55:39

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | coa_mapping_parameter_id | uniqueidentifier | N | PK |  |
| 2 | coa_parameter_name | nvarchar(100) | Y |  |  |
| 3 | ocr_parameter_name | nvarchar(100) | Y |  |  |
| 4 | is_active | nvarchar(3) | N |  |  |
| 5 | create_by | nvarchar(25) | N |  |  |
| 6 | create_date | datetime | N |  |  |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_coa_parameter_mapping | CLUSTERED | PK | coa_mapping_parameter_id |  | 4/26/0/2 |

<a id="t_lims_manage_coa_additional"></a>
#### t_lims_manage_coa_additional

Rows: **257** · Size: 200 KB · Created: 2023-02-08 17:06:52 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | manage_coa_additional_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_rm_id | uniqueidentifier | N | FK→t_wms_item_rm.item_rm_id | DEFAULT (newid()) |
| 3 | analysis_method_id | uniqueidentifier | N | FK→t_lims_analysis_method.analysis_method_id | DEFAULT (newid()) |
| 4 | prefix_limit_id | uniqueidentifier | N | FK→t_lims_prefix_limit.prefix_limit_id | DEFAULT (newid()) |
| 5 | standard_result | nvarchar(50) | Y |  |  |
| 6 | standard_result_between | nvarchar(50) | Y |  |  |
| 7 | test_unit | nvarchar(50) | Y |  |  |
| 8 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 9 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 10 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 11 | update_by | nvarchar(25) | Y |  |  |
| 12 | update_date | datetime | Y |  |  |
| 13 | coa_display_active | bit | Y |  |  |
| 14 | coa_display_sequence | int | Y |  |  |
| 15 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 16 | result | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_manage_coa_additional | CLUSTERED | PK | manage_coa_additional_id |  | 0/1/0/0 |

Referenced by: `t_lims_coa_additional_list`(manage_coa_additional_id), `t_lims_coa_additional_master`(manage_coa_additional_id)

<a id="t_lims_manage_coa_parameter"></a>
#### t_lims_manage_coa_parameter

Rows: **246** · Size: 72 KB · Created: 2026-07-14 10:21:35 · Modified: 2026-07-14 10:27:58

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | manage_coa_parameter_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_rm_id | uniqueidentifier | N | FK→t_wms_item_rm.item_rm_id | DEFAULT (newid()) |
| 3 | coa_parameter_id | uniqueidentifier | N | FK→t_lims_coa_parameter.coa_parameter_id | DEFAULT (newid()) |
| 4 | prefix_limit_id | uniqueidentifier | N | FK→t_lims_prefix_limit.prefix_limit_id | DEFAULT (newid()) |
| 5 | standard_result | nvarchar(50) | Y |  |  |
| 6 | standard_result_between | nvarchar(50) | Y |  |  |
| 7 | test_unit | nvarchar(50) | Y |  |  |
| 8 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 9 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 10 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 11 | update_by | nvarchar(25) | Y |  |  |
| 12 | update_date | datetime | Y |  |  |
| 13 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 14 | sequence | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_manage_coa_parameter | CLUSTERED | PK | manage_coa_parameter_id |  | 46/283/0/9 |

Referenced by: `t_lims_qaqc_coa_parameter_test`(manage_coa_parameter_id)

### Module: LIMS - FG lab results

<a id="t_lims_fg_lab_chemical_brix"></a>
#### t_lims_fg_lab_chemical_brix

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:49 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | brix_percent_value | float | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_brix | CLUSTERED | PK | chemical_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_chemical_dry_basis"></a>
#### t_lims_fg_lab_chemical_dry_basis

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:49 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | db_receiver_no | nvarchar(50) | Y |  |  |
| 12 | db_receiver_weight | float | Y |  |  |
| 13 | db_receiver_weight_before | float | Y |  |  |
| 14 | db_receiver_weight_after | float | Y |  |  |
| 15 | db_percent_value | float | Y |  |  |
| 16 | db_dry_basis | float | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_dry_basis | CLUSTERED | PK | chemical_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_chemical_fat"></a>
#### t_lims_fg_lab_chemical_fat

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:49 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | fat_receiver_no | nvarchar(50) | Y |  |  |
| 12 | fat_receiver_weight | float | Y |  |  |
| 13 | fat_receiver_weight_before | float | Y |  |  |
| 14 | fat_receiver_weight_after | float | Y |  |  |
| 15 | fat_percent_value | float | Y |  |  |
| 16 | fat_beaker_no | nvarchar(50) | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_fat | CLUSTERED | PK | chemical_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_chemical_islb"></a>
#### t_lims_fg_lab_chemical_islb

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:49 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | islb_crusible_no | nvarchar(50) | Y |  |  |
| 12 | islb_sample_weight | float | Y |  |  |
| 13 | islb_weight_before | float | Y |  |  |
| 14 | islb_weight_after | float | Y |  |  |
| 15 | islb_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_islb | CLUSTERED | PK | chemical_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_chemical_kf"></a>
#### t_lims_fg_lab_chemical_kf

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:49 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | kf_weight_1 | float | Y |  |  |
| 12 | kf_weight_2 | float | Y |  |  |
| 13 | kf_h2o_1 | float | Y |  |  |
| 14 | kf_h2o_2 | float | Y |  |  |
| 15 | kf_h2o_avg | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_kf | CLUSTERED | PK | chemical_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_chemical_lod"></a>
#### t_lims_fg_lab_chemical_lod

Rows: **744** · Size: 392 KB · Created: 2022-12-13 13:11:49 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | lod_receiver_no | nvarchar(50) | Y |  |  |
| 12 | lod_receiver_weight | float | Y |  |  |
| 13 | lod_receiver_weight_before | float | Y |  |  |
| 14 | lod_receiver_weight_after | float | Y |  |  |
| 15 | lod_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical | CLUSTERED | PK | chemical_fg_lab_id |  | 8/26/0/11 |

<a id="t_lims_fg_lab_chemical_moisture"></a>
#### t_lims_fg_lab_chemical_moisture

Rows: **0** · Size: 0 KB · Created: 2026-09-01 15:04:08 · Modified: 2026-09-01 15:04:08

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | lod_receiver_no | nvarchar(50) | Y |  |  |
| 12 | lod_receiver_weight | float | Y |  |  |
| 13 | lod_receiver_weight_before | float | Y |  |  |
| 14 | lod_receiver_weight_after | float | Y |  |  |
| 15 | lod_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_moisture | CLUSTERED | PK | chemical_fg_lab_id |  | 0/35/0/11 |

<a id="t_lims_fg_lab_chemical_msg"></a>
#### t_lims_fg_lab_chemical_msg

Rows: **124** · Size: 200 KB · Created: 2022-12-13 13:11:49 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | msg_sample | float | Y |  |  |
| 12 | msg_dilution | float | Y |  |  |
| 13 | msg_value_1 | float | Y |  |  |
| 14 | msg_value_2 | float | Y |  |  |
| 15 | msg_value_avg | float | Y |  |  |
| 16 | msg_percent_value | float | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_msg | CLUSTERED | PK | chemical_fg_lab_id |  | 0/19/0/3 |

<a id="t_lims_fg_lab_chemical_nacl"></a>
#### t_lims_fg_lab_chemical_nacl

Rows: **7,439** · Size: 2,760 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | mfg_date | date | Y |  |  |
| 12 | code | nvarchar(50) | Y |  |  |
| 13 | nacl_sample | float | Y |  |  |
| 14 | nacl_dilution_vf | float | Y |  |  |
| 15 | nacl_dilution_pp | float | Y |  |  |
| 16 | nacl_agno3 | float | Y |  |  |
| 17 | nacl_percent_value | float | Y |  |  |
| 18 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 19 | nacl_concentration | float | Y |  |  |
| 20 | nacl_electrode | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_nacl | CLUSTERED | PK | chemical_fg_lab_id |  | 0/20/0/3 |

<a id="t_lims_fg_lab_chemical_ntg"></a>
#### t_lims_fg_lab_chemical_ntg

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ntg_sample | float | Y |  |  |
| 12 | ntg_normality_h2so4 | float | Y |  |  |
| 13 | ntg_blank | float | Y |  |  |
| 14 | ntg_h2so4 | float | Y |  |  |
| 15 | ntg_percent_value | float | Y |  |  |
| 16 | ntg_ppm_value | float | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_ntg | CLUSTERED | PK | chemical_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_chemical_ph"></a>
#### t_lims_fg_lab_chemical_ph

Rows: **7,563** · Size: 2,632 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ph_value_1 | float | Y |  |  |
| 12 | ph_value_2 | float | Y |  |  |
| 13 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 14 | temp_value_1 | float | Y |  |  |
| 15 | temp_value_2 | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_ph | CLUSTERED | PK | chemical_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_chemical_pt"></a>
#### t_lims_fg_lab_chemical_pt

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | pt_sample | float | Y |  |  |
| 12 | pt_normality_h2so4 | float | Y |  |  |
| 13 | pt_blank | float | Y |  |  |
| 14 | pt_h2so4 | float | Y |  |  |
| 15 | pt_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_pt | CLUSTERED | PK | chemical_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_chemical_pt_ingredients"></a>
#### t_lims_fg_lab_chemical_pt_ingredients

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | pti_sample | float | Y |  |  |
| 12 | pti_normality_h2so4 | float | Y |  |  |
| 13 | pti_blank | float | Y |  |  |
| 14 | pti_h2so4 | float | Y |  |  |
| 15 | pti_percent_value | float | Y |  |  |
| 16 | pti_dry_basis | float | Y |  |  |
| 17 | pti_ingredients | float | Y |  |  |
| 18 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_pt_ingredients | CLUSTERED | PK | chemical_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_chemical_sd"></a>
#### t_lims_fg_lab_chemical_sd

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | sd_sample | float | Y |  |  |
| 12 | sd_dilution | float | Y |  |  |
| 13 | sd_concentration | float | Y |  |  |
| 14 | sd_hcl | float | Y |  |  |
| 15 | sd_percent_na2co3 | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_sd | CLUSTERED | PK | chemical_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_chemical_tsugar"></a>
#### t_lims_fg_lab_chemical_tsugar

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | tsugar_temperature_before | float | Y |  |  |
| 12 | tsugar_temperature_after | float | Y |  |  |
| 13 | tsugar_sample | float | Y |  |  |
| 14 | tsugar_dilution | float | Y |  |  |
| 15 | tsugar_na2s2o3 | float | Y |  |  |
| 16 | tsugar_blank | float | Y |  |  |
| 17 | tsugar_mg_glucose | float | Y |  |  |
| 18 | tsugar_percent_value | float | Y |  |  |
| 19 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 20 | tsugar_dilution_2 | float | Y |  |  |
| 21 | tsugar_ml_tested_1 | float | Y |  |  |
| 22 | tsugar_ml_tested_2 | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_chemical_tsugar | CLUSTERED | PK | chemical_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_bacillus"></a>
#### t_lims_fg_lab_microbio_bacillus

Rows: **3,991** · Size: 1,864 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | bcl_myp_colony_count_1 | float | Y |  |  |
| 12 | bcl_myp_colony_count_2 | float | Y |  |  |
| 13 | bcl_myp_use_colony_count_1 | float | Y |  |  |
| 14 | bcl_myp_use_colony_count_2 | float | Y |  |  |
| 15 | bcl_tsba_colony_count_1 | float | Y |  |  |
| 16 | bcl_tsba_colony_count_2 | float | Y |  |  |
| 17 | bcl_calculate_value_1 | float | Y |  |  |
| 18 | bcl_calculate_value_2 | float | Y |  |  |
| 19 | bcl_dilution | float | Y |  |  |
| 20 | bcl_interprete_value | nvarchar(20) | Y |  |  |
| 21 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_bacillus | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_c_perfringens_cfu"></a>
#### t_lims_fg_lab_microbio_c_perfringens_cfu

Rows: **1,238** · Size: 712 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | cpfgc_colony_count_1 | float | Y |  |  |
| 12 | cpfgc_colony_count_2 | float | Y |  |  |
| 13 | cpfgc_dilution | float | Y |  |  |
| 14 | cpfgc_calculate_value | float | Y |  |  |
| 15 | cpfgc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 17 | cpfgc_colony_choose_1 | float | Y |  |  |
| 18 | cpfgc_colony_choose_2 | float | Y |  |  |
| 19 | cpfgc_colony_use_1 | float | Y |  |  |
| 20 | cpfgc_colony_use_2 | float | Y |  |  |
| 21 | cpfgc_calculate_value_1 | float | Y |  |  |
| 22 | cpfgc_calculate_value_2 | float | Y |  |  |
| 23 | cpfgc_sample | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_c_perfringens_cfu | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_c_perfringens_nd"></a>
#### t_lims_fg_lab_microbio_c_perfringens_nd

Rows: **85** · Size: 200 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | cpfgn_colony_count_1 | float | Y |  |  |
| 12 | cpfgn_colony_count_2 | float | Y |  |  |
| 13 | cpfgn_dilution | float | Y |  |  |
| 14 | cpfgn_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_c_perfringens_nd | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_coliform_cfu"></a>
#### t_lims_fg_lab_microbio_coliform_cfu

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | clfc_colony_count_1 | float | Y |  |  |
| 12 | clfc_colony_count_2 | float | Y |  |  |
| 13 | clfc_dilution | float | Y |  |  |
| 14 | clfc_calculate_value | float | Y |  |  |
| 15 | clfc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_coliform_cfu | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_coliform_mpn"></a>
#### t_lims_fg_lab_microbio_coliform_mpn

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | clfm_positive_tube_1 | float | Y |  |  |
| 12 | clfm_positive_tube_2 | float | Y |  |  |
| 13 | clfm_positive_tube_3 | float | Y |  |  |
| 14 | clfm_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_coliform_mpn | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_coliform_nd"></a>
#### t_lims_fg_lab_microbio_coliform_nd

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | clfn_colony_count_1 | float | Y |  |  |
| 12 | clfn_colony_count_2 | float | Y |  |  |
| 13 | clfn_dilution | float | Y |  |  |
| 14 | clfn_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_coliform_nd | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_ecoli_cfu"></a>
#### t_lims_fg_lab_microbio_ecoli_cfu

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | eclc_colony_count_1 | float | Y |  |  |
| 12 | eclc_colony_count_2 | float | Y |  |  |
| 13 | eclc_dilution | float | Y |  |  |
| 14 | eclc_calculate_value | float | Y |  |  |
| 15 | eclc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_ecoli_cfu | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_ecoli_mpn"></a>
#### t_lims_fg_lab_microbio_ecoli_mpn

Rows: **5,700** · Size: 1,992 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | eclm_positive_tube_1 | float | Y |  |  |
| 12 | eclm_positive_tube_2 | float | Y |  |  |
| 13 | eclm_positive_tube_3 | float | Y |  |  |
| 14 | eclm_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_ecoli_mpn | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_ecoli_nd"></a>
#### t_lims_fg_lab_microbio_ecoli_nd

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ecln_colony_count_1 | float | Y |  |  |
| 12 | ecln_colony_count_2 | float | Y |  |  |
| 13 | ecln_dilution | float | Y |  |  |
| 14 | ecln_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_ecoli_nd | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_mold"></a>
#### t_lims_fg_lab_microbio_mold

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | m_colony_count_1 | float | Y |  |  |
| 12 | m_colony_count_2 | float | Y |  |  |
| 13 | m_dilution | float | Y |  |  |
| 14 | m_calculate_value | float | Y |  |  |
| 15 | m_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_mold | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_mpn_standard"></a>
#### t_lims_fg_lab_microbio_mpn_standard

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | mpn_id | uniqueidentifier | N | PK |  |
| 2 | pt1 | float | N |  |  |
| 3 | pt2 | float | N |  |  |
| 4 | pt3 | float | N |  |  |
| 5 | mpn | nvarchar(10) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_mpn_standard | CLUSTERED | PK | mpn_id |  | 0/0/0/0 |

<a id="t_lims_fg_lab_microbio_s_aureus_cfu"></a>
#### t_lims_fg_lab_microbio_s_aureus_cfu

Rows: **956** · Size: 456 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | sac_colony_count_1 | float | Y |  |  |
| 12 | sac_colony_count_2 | float | Y |  |  |
| 13 | sac_dilution | float | Y |  |  |
| 14 | sac_calculate_value | float | Y |  |  |
| 15 | sac_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 17 | sac_volume | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_s_aureus_cfu | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_s_aureus_nd"></a>
#### t_lims_fg_lab_microbio_s_aureus_nd

Rows: **368** · Size: 200 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | san_colony_count_1 | float | Y |  |  |
| 12 | san_colony_count_2 | float | Y |  |  |
| 13 | san_dilution | float | Y |  |  |
| 14 | san_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_s_aureus_nd | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_salmonella"></a>
#### t_lims_fg_lab_microbio_salmonella

Rows: **1,322** · Size: 520 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | smnl_interprete_value | nvarchar(20) | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_salmonella | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_tpc"></a>
#### t_lims_fg_lab_microbio_tpc

Rows: **5,700** · Size: 2,120 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | tpc_colony_count_1 | float | Y |  |  |
| 12 | tpc_colony_count_2 | float | Y |  |  |
| 13 | tpc_dilution | float | Y |  |  |
| 14 | tpc_calculate_value | float | Y |  |  |
| 15 | tpc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_tpc | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_tpc_swab"></a>
#### t_lims_fg_lab_microbio_tpc_swab

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | tpcs_colony_count_1 | float | Y |  |  |
| 12 | tpcs_colony_count_2 | float | Y |  |  |
| 13 | tpcs_volume | float | Y |  |  |
| 14 | tpcs_dilution | float | Y |  |  |
| 15 | tpcs_calculate_value | float | Y |  |  |
| 16 | tpcs_interprete_value | nvarchar(20) | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_tpc_swab | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_yeast"></a>
#### t_lims_fg_lab_microbio_yeast

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | y_colony_count_1 | float | Y |  |  |
| 12 | y_colony_count_2 | float | Y |  |  |
| 13 | y_dilution | float | Y |  |  |
| 14 | y_calculate_value | float | Y |  |  |
| 15 | y_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_yeast | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_microbio_yeast_mold"></a>
#### t_lims_fg_lab_microbio_yeast_mold

Rows: **5,696** · Size: 2,056 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ym_colony_count_1 | float | Y |  |  |
| 12 | ym_colony_count_2 | float | Y |  |  |
| 13 | ym_dilution | float | Y |  |  |
| 14 | ym_calculate_value | float | Y |  |  |
| 15 | ym_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_microbio_yeast_mold | CLUSTERED | PK | microbio_fg_lab_id |  | 0/18/0/3 |

<a id="t_lims_fg_lab_sensory"></a>
#### t_lims_fg_lab_sensory

Rows: **3,838** · Size: 2,120 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory | CLUSTERED | PK | sensory_fg_lab_id |  | 0/23/0/3 |

<a id="t_lims_fg_lab_sensory_appearance"></a>
#### t_lims_fg_lab_sensory_appearance

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_appearance | CLUSTERED | PK | sensory_fg_lab_id |  | 0/17/0/3 |

<a id="t_lims_fg_lab_sensory_checklist"></a>
#### t_lims_fg_lab_sensory_checklist

Rows: **6** · Size: 72 KB · Created: 2022-12-13 13:11:50 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_bulk_checklist_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_rm_code | nvarchar(50) | Y |  |  |
| 3 | inspection_appearance_dry | bit | Y |  |  |
| 4 | inspection_appearance_moist | bit | Y |  |  |
| 5 | inspection_color_weaker | bit | Y |  |  |
| 6 | inspection_color_darker | bit | Y |  |  |
| 7 | inspection_odour_weaker | bit | Y |  |  |
| 8 | inspection_odour_darker | bit | Y |  |  |
| 9 | inspection_taste_weaker | bit | Y |  |  |
| 10 | inspection_taste_darker | bit | Y |  |  |
| 11 | solution_appearance_liquid | bit | Y |  |  |
| 12 | solution_appearance_concentrated | bit | Y |  |  |
| 13 | solution_color_weaker | bit | Y |  |  |
| 14 | solution_color_darker | bit | Y |  |  |
| 15 | solution_odour_weaker | bit | Y |  |  |
| 16 | solution_odour_darker | bit | Y |  |  |
| 17 | solution_taste_weaker | bit | Y |  |  |
| 18 | solution_taste_darker | bit | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_checklist | CLUSTERED | PK | sensory_bulk_checklist_id |  | 0/0/0/0 |

<a id="t_lims_fg_lab_sensory_checklist_cook_do"></a>
#### t_lims_fg_lab_sensory_checklist_cook_do

Rows: **6** · Size: 72 KB · Created: 2023-01-31 10:18:17 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_checklist_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_rm_code | nvarchar(50) | Y |  |  |
| 3 | inspection_appearance | bit | Y |  |  |
| 4 | inspection_smell | bit | Y |  |  |
| 5 | inspection_flavour | bit | Y |  |  |
| 6 | inspection_taste | bit | Y |  |  |
| 7 | inspection_saltiness | bit | Y |  |  |
| 8 | inspection_texture | bit | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_checklist_cook_do | CLUSTERED | PK | sensory_fg_checklist_id |  | 0/0/0/0 |

<a id="t_lims_fg_lab_sensory_checklist_quick_meal"></a>
#### t_lims_fg_lab_sensory_checklist_quick_meal

Rows: **2** · Size: 72 KB · Created: 2025-05-16 13:55:06 · Modified: 2025-05-16 13:55:06

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_checklist_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_rm_code | nvarchar(50) | Y |  |  |
| 3 | qm_appearance_homogeneous | bit | Y |  |  |
| 4 | qm_appearance_heterogeneous | bit | Y |  |  |
| 5 | qm_color_lighter | bit | Y |  |  |
| 6 | qm_color_darker | bit | Y |  |  |
| 7 | qm_taste_milder | bit | Y |  |  |
| 8 | qm_taste_richer | bit | Y |  |  |
| 9 | qm_flavour_weaker | bit | Y |  |  |
| 10 | qm_flavour_stronger | bit | Y |  |  |
| 11 | qm_texture_thicker | bit | Y |  |  |
| 12 | qm_texture_thinner | bit | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_checklist_quick_meal | CLUSTERED | PK | sensory_fg_checklist_id |  | 0/0/0/0 |

<a id="t_lims_fg_lab_sensory_color"></a>
#### t_lims_fg_lab_sensory_color

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_result_value | nvarchar(20) | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_color | CLUSTERED | PK | sensory_fg_lab_id |  | 0/17/0/3 |

<a id="t_lims_fg_lab_sensory_color_a"></a>
#### t_lims_fg_lab_sensory_color_a

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_a_value_1 | float | Y |  |  |
| 12 | color_a_value_2 | float | Y |  |  |
| 13 | color_a_value_avg | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_color_a | CLUSTERED | PK | sensory_fg_lab_id |  | 0/17/0/3 |

<a id="t_lims_fg_lab_sensory_color_b"></a>
#### t_lims_fg_lab_sensory_color_b

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_b_value_1 | float | Y |  |  |
| 12 | color_b_value_2 | float | Y |  |  |
| 13 | color_b_value_avg | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_color_b | CLUSTERED | PK | sensory_fg_lab_id |  | 0/17/0/3 |

<a id="t_lims_fg_lab_sensory_color_l"></a>
#### t_lims_fg_lab_sensory_color_l

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_l_value_1 | float | Y |  |  |
| 12 | color_l_value_2 | float | Y |  |  |
| 13 | color_l_value_avg | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_color_l | CLUSTERED | PK | sensory_fg_lab_id |  | 0/17/0/3 |

<a id="t_lims_fg_lab_sensory_cook_do"></a>
#### t_lims_fg_lab_sensory_cook_do

Rows: **36,790** · Size: 13,064 KB · Created: 2023-01-19 16:02:25 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance | float | Y |  |  |
| 12 | inspection_smell | float | Y |  |  |
| 13 | inspection_flavour | float | Y |  |  |
| 14 | inspection_taste | float | Y |  |  |
| 15 | inspection_saltiness | float | Y |  |  |
| 16 | inspection_texture | float | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 18 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 19 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_cook_do | CLUSTERED | PK | sensory_fg_lab_id |  | 0/17/0/3 |

<a id="t_lims_fg_lab_sensory_flavor"></a>
#### t_lims_fg_lab_sensory_flavor

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:51 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_flavor | CLUSTERED | PK | sensory_fg_lab_id |  | 0/17/0/3 |

<a id="t_lims_fg_lab_sensory_odour"></a>
#### t_lims_fg_lab_sensory_odour

Rows: **0** · Size: 0 KB · Created: 2022-12-13 13:11:51 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_odour | CLUSTERED | PK | sensory_fg_lab_id |  | 0/17/0/3 |

<a id="t_lims_fg_lab_sensory_quick_meal"></a>
#### t_lims_fg_lab_sensory_quick_meal

Rows: **270** · Size: 200 KB · Created: 2025-05-16 13:55:05 · Modified: 2025-05-16 13:55:06

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_fg_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | Y |  |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | qm_appearance_homogeneous | float | Y |  |  |
| 11 | qm_appearance_heterogeneous | float | Y |  |  |
| 12 | qm_color_lighter | float | Y |  |  |
| 13 | qm_color_darker | float | Y |  |  |
| 14 | qm_taste_milder | float | Y |  |  |
| 15 | qm_taste_richer | float | Y |  |  |
| 16 | qm_flavour_weaker | float | Y |  |  |
| 17 | qm_flavour_stronger | float | Y |  |  |
| 18 | qm_texture_thicker | float | Y |  |  |
| 19 | qm_texture_thinner | float | Y |  |  |
| 20 | remark | nvarchar(500) | Y |  |  |
| 21 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 22 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 23 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_fg_lab_sensory_quick_meal | CLUSTERED | PK | sensory_fg_lab_id |  | 0/3/0/3 |

### Module: LIMS - Master / config

<a id="t_lims_update_bulk_seq"></a>
#### t_lims_Update_bulk_Seq

Rows: **267** · Size: 72 KB · Created: 2022-01-11 16:35:06 · Modified: 2022-01-11 16:35:06 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | Bulk_Code | nvarchar(50) | Y |  |  |
| 2 | RM_Code | nvarchar(50) | Y |  |  |
| 3 | SEQ | nvarchar(50) | Y |  |  |

<a id="t_lims_analysis_method"></a>
#### t_lims_analysis_method

Rows: **244** · Size: 200 KB · Created: 2021-09-15 14:48:16 · Modified: 2026-02-11 11:10:57

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | analysis_method_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | test_item_no | nvarchar(50) | Y |  |  |
| 3 | test_item_name | nvarchar(100) | Y |  |  |
| 4 | test_method_name | nvarchar(100) | Y |  |  |
| 5 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 6 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 11 | analysis_group | nvarchar(50) | Y |  |  |
| 12 | remark | nvarchar(255) | Y |  |  |
| 22 | pm_mapping | nvarchar(50) | Y |  |  |
| 23 | test_item_coa_display_name | nvarchar(100) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_analysis_method | CLUSTERED | PK | analysis_method_id |  | 134/484/0/0 |

Referenced by: `t_lims_manage_coa_additional`(analysis_method_id), `t_lims_manage_method_item`(analysis_method_id)

<a id="t_lims_code_day"></a>
#### t_lims_code_day

Rows: **31** · Size: 72 KB · Created: 2023-02-16 12:39:32 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | code_day_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | day | nvarchar(2) | Y |  |  |
| 3 | code | nvarchar(2) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_code_day | CLUSTERED | PK | code_day_id |  | 0/0/0/0 |

<a id="t_lims_documents"></a>
#### t_lims_documents

Rows: **33,843** · Size: 12,936 KB · Created: 2021-08-26 15:17:20 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | document_id | int | N | PK | IDENTITY |
| 2 | pk_id | uniqueidentifier | N |  |  |
| 3 | document_group | nvarchar(64) | Y |  |  |
| 4 | document_type | nvarchar(256) | Y |  |  |
| 5 | document_code | nvarchar(64) | Y |  |  |
| 6 | document_name | nvarchar(256) | Y |  |  |
| 7 | document_path | nvarchar(1024) | Y |  |  |
| 8 | description | nvarchar(1024) | Y |  |  |
| 9 | udf1 | nvarchar(512) | Y |  |  |
| 10 | udf2 | nvarchar(512) | Y |  |  |
| 11 | udf3 | nvarchar(512) | Y |  |  |
| 12 | is_active | bit | Y |  | DEFAULT ((1)) |
| 13 | create_by | nvarchar(25) | Y |  |  |
| 14 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 15 | update_by | nvarchar(25) | Y |  |  |
| 16 | update_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_documents_1 | CLUSTERED | PK | document_id |  | 1/213/0/1 |

<a id="t_lims_halal"></a>
#### t_lims_halal

Rows: **0** · Size: 0 KB · Created: 2021-09-22 17:38:27 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | halal_id | uniqueidentifier | N | PK |  |
| 2 | item_master_id | uniqueidentifier | N | FK→t_wms_item.item_master_id |  |
| 3 | raw_material_name | nvarchar(200) | Y |  |  |
| 4 | supplier_id | uniqueidentifier | N | FK→t_wms_supplier.supplier_id | DEFAULT (newid()); Primary Key Identifier. (GUID) |
| 5 | supplier_certificate_no | nvarchar(50) | Y |  |  |
| 6 | supplier_valid_date | datetime | Y |  |  |
| 7 | manufacturer_id | uniqueidentifier | N | FK→t_lims_manufacturer.manufacturer_id | DEFAULT (newid()) |
| 8 | manufacturer_certificate_no | nvarchar(50) | Y |  |  |
| 9 | manufacturer_valid_date | datetime | Y |  |  |
| 10 | description | nvarchar(200) | Y |  | Description. |
| 11 | remark | nvarchar(200) | Y |  |  |
| 12 | user_def1 | nvarchar(50) | Y |  |  |
| 13 | user_def2 | nvarchar(50) | Y |  |  |
| 14 | user_def3 | nvarchar(50) | Y |  |  |
| 15 | user_def4 | nvarchar(50) | Y |  |  |
| 16 | user_def5 | nvarchar(50) | Y |  |  |
| 17 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 18 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM'); User ID of the person that create the record. |
| 19 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 20 | update_by | nvarchar(25) | Y |  |  |
| 21 | update_date | datetime | Y |  |  |
| 22 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_halal | CLUSTERED | PK | halal_id |  | 0/1/0/0 |

<a id="t_lims_manage_method_item"></a>
#### t_lims_manage_method_item

Rows: **5,955** · Size: 2,120 KB · Created: 2021-09-20 12:15:20 · Modified: 2026-09-01 14:16:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | manage_method_item_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_rm_id | uniqueidentifier | N | FK→t_wms_item_rm.item_rm_id | DEFAULT (newid()) |
| 3 | analysis_method_id | uniqueidentifier | N | FK→t_lims_analysis_method.analysis_method_id | DEFAULT (newid()) |
| 4 | prefix_limit_id | uniqueidentifier | N | FK→t_lims_prefix_limit.prefix_limit_id | DEFAULT (newid()) |
| 5 | frequency_type | nvarchar(100) | Y |  |  |
| 6 | standard_result | nvarchar(50) | Y |  |  |
| 7 | standard_result_between | nvarchar(50) | Y |  |  |
| 8 | test_unit | nvarchar(50) | Y |  |  |
| 9 | test_days | int | N |  |  |
| 10 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 11 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 12 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 13 | update_by | nvarchar(25) | Y |  |  |
| 14 | update_date | datetime | Y |  |  |
| 15 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 16 | supplier_id | uniqueidentifier | Y | FK→t_wms_supplier.supplier_id |  |
| 17 | manufacturer_id | uniqueidentifier | Y |  |  |
| 18 | prefix_meaning | nvarchar(50) | Y |  |  |
| 19 | chemical_loss_on_dry | bit | Y |  |  |
| 20 | chemical_fat | bit | Y |  |  |
| 21 | chemical_msg | bit | Y |  |  |
| 22 | chemical_nacl | bit | Y |  |  |
| 23 | chemical_t_sugar | bit | Y |  |  |
| 24 | chemical_tn1 | bit | Y |  |  |
| 25 | chemical_tn2 | bit | Y |  |  |
| 26 | chemical_insoluble | bit | Y |  |  |
| 27 | chemical_sodium_carbonate | bit | Y |  |  |
| 28 | chemical_brix | bit | Y |  |  |
| 29 | chemical_karl_fisher | bit | Y |  |  |
| 30 | chemical_ph | bit | Y |  |  |
| 31 | microbio_lab | nvarchar(50) | Y |  |  |
| 32 | sensory_lab | nvarchar(50) | Y |  |  |
| 33 | chemical_dry_basis | bit | Y |  |  |
| 34 | chemical_ingredients | bit | Y |  |  |
| 35 | coa_display_active | bit | Y |  |  |
| 36 | coa_display_sequence | int | Y |  |  |
| 37 | coa_standard_result | nvarchar(50) | Y |  |  |
| 38 | coa_standard_result_between | nvarchar(50) | Y |  |  |
| 39 | test_report_active | bit | Y |  | DEFAULT ((1)) |
| 40 | remark | nvarchar(500) | Y |  |  |
| 41 | chemical_moisture | bit | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_manage_method_item | CLUSTERED | PK | manage_method_item_id |  | 2650/3127/0/60 |

Referenced by: `t_lims_qaqc_analysis_test_bulk`(manage_method_item_id), `t_lims_qaqc_analysis_test_fg`(manage_method_item_id), `t_lims_qaqc_analysis_test`(manage_method_item_id)

<a id="t_lims_manage_process_control"></a>
#### t_lims_manage_process_control

Rows: **1,008** · Size: 592 KB · Created: 2022-09-28 16:01:28 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | manage_process_control_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_rm_id | uniqueidentifier | N | FK→t_wms_item_rm.item_rm_id | DEFAULT (newid()) |
| 3 | process_control_id | uniqueidentifier | N | FK→t_lims_process_control.process_control_id | DEFAULT (newid()) |
| 4 | prefix_limit_id | uniqueidentifier | N | FK→t_lims_prefix_limit.prefix_limit_id | DEFAULT (newid()) |
| 5 | standard_result | nvarchar(50) | Y |  |  |
| 6 | standard_result_between | nvarchar(50) | Y |  |  |
| 7 | test_unit | nvarchar(50) | Y |  |  |
| 8 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 9 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 10 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 11 | update_by | nvarchar(25) | Y |  |  |
| 12 | update_date | datetime | Y |  |  |
| 13 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 14 | sequence | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_manage_process_control | CLUSTERED | PK | manage_process_control_id |  | 15/4/0/0 |
| idx_manage_process_control_id | NONCLUSTERED |  | manage_process_control_id |  | 0/0/0/0 |

Referenced by: `t_lims_qaqc_process_control_bulk_test`(manage_process_control_id), `t_lims_qaqc_process_control_fg_test`(manage_process_control_id)

<a id="t_lims_manufacturer"></a>
#### t_lims_manufacturer

Rows: **64** · Size: 200 KB · Created: 2021-08-06 01:02:53 · Modified: 2024-12-03 15:12:30

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | manufacturer_id | uniqueidentifier | N | PK | DEFAULT (newid()); Primary Key Identifier. (GUID) |
| 2 | manufacturer_code | nvarchar(40) | N |  | The supplier code used for identifying the supplier/vendor.  It is the human understandable code associated with the owner. |
| 3 | manufacturer_name | nvarchar(200) | N |  | Supplier/vendor Name |
| 4 | supplier_id | uniqueidentifier | N |  | DEFAULT (newid()); Primary Key Identifier. (GUID) |
| 5 | description | nvarchar(200) | Y |  | Description. |
| 6 | addr_line_1 | nvarchar(300) | Y |  | Address line 1 for the supplier/vendor.  This column is not required for all operations and is used primarily for reporting purposes. |
| 7 | addr_line_2 | nvarchar(300) | Y |  | Address line 2 for the supplier/vendor.  This column is not required for all operations and is used primarily for reporting purposes. |
| 8 | addr_line_3 | nvarchar(300) | Y |  | Address line 3 for the supplier/vendor.  This column is not required for all operations and is used primarily for reporting purposes. |
| 9 | city | nvarchar(100) | Y |  | City for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 10 | province | nvarchar(100) | Y |  | Province/state for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 11 | postal_code | nvarchar(50) | Y |  | Postal code for supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 12 | country_code | nvarchar(10) | Y |  | Country Code for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 13 | country_name | nvarchar(100) | Y |  | Country name for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 14 | phone | nvarchar(50) | Y |  | Phone number for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 15 | fax | nvarchar(50) | Y |  | Fax address for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 16 | email | nvarchar(200) | Y |  | Email address for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 17 | contact | nvarchar(200) | Y |  | Contact at eth supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 18 | category | nvarchar(50) | Y |  | Category for the supplier/vendor.  Used as a means for grouping the supplier/vendor. |
| 19 | priority | nvarchar(10) | Y |  | Priority of the supplier/vendor.  Note that it is a text column and would be sorted as a character rather than a number. |
| 20 | user_def1 | nvarchar(50) | Y |  |  |
| 21 | user_def2 | nvarchar(50) | Y |  |  |
| 22 | user_def3 | nvarchar(50) | Y |  |  |
| 23 | user_def4 | nvarchar(50) | Y |  |  |
| 24 | user_def5 | nvarchar(50) | Y |  |  |
| 25 | user_def6 | nvarchar(50) | Y |  |  |
| 26 | user_def7 | float | Y |  |  |
| 27 | user_def8 | float | Y |  |  |
| 28 | user_def9 | datetime | Y |  |  |
| 29 | user_def10 | datetime | Y |  |  |
| 30 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 31 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM'); User ID of the person that create the record. |
| 32 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 33 | update_by | nvarchar(25) | Y |  |  |
| 34 | update_date | datetime | Y |  |  |
| 35 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_manufacturer | CLUSTERED | PK | manufacturer_id |  | 0/0/0/0 |

Referenced by: `t_lims_halal`(manufacturer_id), `t_lims_transaction`(manufacturer_id)

<a id="t_lims_master_file"></a>
#### t_lims_master_file

Rows: **3** · Size: 72 KB · Created: 2021-12-17 11:58:13 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | master_file_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | master_file_name | nvarchar(256) | Y |  |  |
| 3 | master_file_path | nvarchar(1024) | Y |  |  |
| 4 | remark | nvarchar(200) | Y |  |  |
| 5 | create_by | nvarchar(25) | Y |  |  |
| 6 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_master_file | CLUSTERED | PK | master_file_id |  | 0/0/0/0 |

<a id="t_lims_packing_machine"></a>
#### t_lims_packing_machine

Rows: **20** · Size: 72 KB · Created: 2022-10-17 12:09:30 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | packing_machine_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | packing_machine_code | nvarchar(100) | Y |  |  |
| 3 | packing_machine_name | nvarchar(200) | Y |  |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 5 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM') |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_packing_machine | CLUSTERED | PK | packing_machine_id |  | 78/0/0/0 |

Referenced by: `t_wms_wh_item_packing_machine`(packing_machine_id)

<a id="t_lims_prefix_limit"></a>
#### t_lims_prefix_limit

Rows: **10** · Size: 72 KB · Created: 2021-08-05 01:52:40 · Modified: 2026-07-14 10:21:35

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | prefix_limit_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | prefix_limit | nvarchar(50) | Y |  |  |
| 3 | prefix_limit_name | nvarchar(5) | Y |  |  |
| 4 | prefix_limit_description | nvarchar(100) | Y |  |  |
| 5 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 6 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_prefix_limit | CLUSTERED | PK | prefix_limit_id |  | 759/42/0/0 |

Referenced by: `t_lims_manage_coa_additional`(prefix_limit_id), `t_lims_manage_coa_parameter`(prefix_limit_id), `t_lims_manage_method_item`(prefix_limit_id), `t_lims_manage_process_control`(prefix_limit_id), `t_st_manage_method_item`(prefix_limit_id), `t_sw_manage_method_item`(prefix_limit_id)

<a id="t_lims_process_control"></a>
#### t_lims_process_control

Rows: **176** · Size: 200 KB · Created: 2022-09-28 15:57:57 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | process_control_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | process_control_name | nvarchar(100) | Y |  |  |
| 3 | process_control_description | nvarchar(200) | Y |  |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM'); User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_process_control | CLUSTERED | PK | process_control_id |  | 15/3/0/0 |

Referenced by: `t_lims_manage_process_control`(process_control_id)

<a id="t_lims_qmr_signature"></a>
#### t_lims_qmr_signature

Rows: **1** · Size: 72 KB · Created: 2023-02-23 15:13:53 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | qmr_signature_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | qmr_name | nvarchar(200) | Y |  |  |
| 3 | qmr_lastname | nvarchar(200) | Y |  |  |
| 4 | qmr_signature_name | nvarchar(200) | Y |  |  |
| 5 | qmr_signature_file_name | nvarchar(200) | Y |  |  |
| 6 | qmr_signature_url | nvarchar(1000) | Y |  |  |
| 7 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 8 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 9 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 10 | update_by | nvarchar(25) | Y |  |  |
| 11 | update_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qmr_signature | CLUSTERED | PK | qmr_signature_id |  | 0/0/0/0 |

<a id="t_lims_running_lot_bulk"></a>
#### t_lims_running_lot_bulk

Rows: **1,731** · Size: 392 KB · Created: 2022-01-05 08:51:42 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_lot_bulk_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_item_master_id | uniqueidentifier | Y |  |  |
| 3 | line | nvarchar(20) | Y |  |  |
| 4 | running_number | int | Y |  |  |
| 5 | digit | int | Y |  |  |
| 6 | prefix | nvarchar(3) | Y |  |  |
| 7 | building | nchar(10) | Y |  |  |
| 8 | year | nvarchar(4) | Y |  |  |
| 9 | month | nvarchar(2) | Y |  |  |
| 10 | day | nvarchar(2) | Y |  |  |
| 11 | bulk_group | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_running_lot_bulk | CLUSTERED | PK | running_lot_bulk_id |  | 0/0/0/0 |

<a id="t_lims_running_lot_fg"></a>
#### t_lims_running_lot_fg

Rows: **1,151** · Size: 264 KB · Created: 2022-10-17 09:32:48 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_lot_fg_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_item_master_id | uniqueidentifier | Y |  |  |
| 3 | line | nvarchar(20) | Y |  |  |
| 4 | running_number | int | Y |  |  |
| 5 | digit | int | Y |  |  |
| 6 | prefix | nvarchar(3) | Y |  |  |
| 7 | building | nchar(10) | Y |  |  |
| 8 | year | nvarchar(4) | Y |  |  |
| 9 | month | nvarchar(2) | Y |  |  |
| 10 | day | nvarchar(2) | Y |  |  |
| 11 | fg_group | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_running_lot_fg | CLUSTERED | PK | running_lot_fg_id |  | 0/0/0/0 |

<a id="t_lims_running_rm"></a>
#### t_lims_running_rm

Rows: **1** · Size: 72 KB · Created: 2022-01-19 10:47:29 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_rm_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | running_number | int | Y |  |  |
| 3 | digit | int | Y |  |  |
| 4 | prefix | nvarchar(3) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_running_rm | CLUSTERED | PK | running_rm_id |  | 0/0/0/0 |

<a id="t_lims_selection_status"></a>
#### t_lims_selection_status

Rows: **7** · Size: 72 KB · Created: 2021-08-05 00:13:07 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | selection_status_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | selection_status | nvarchar(50) | Y |  |  |
| 3 | selection_status_description | nvarchar(100) | Y |  |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 10 | sequence | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_selection_status | CLUSTERED | PK | selection_status_id |  | 0/36/0/0 |

<a id="t_lims_staff_signature"></a>
#### t_lims_staff_signature

Rows: **16** · Size: 72 KB · Created: 2024-10-17 12:49:56 · Modified: 2025-05-28 17:21:15

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | staff_signature_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | staff_name | nvarchar(200) | Y |  |  |
| 3 | staff_lastname | nvarchar(200) | Y |  |  |
| 4 | staff_signature_name | nvarchar(200) | Y |  |  |
| 5 | staff_signature_file_name | nvarchar(200) | Y |  |  |
| 6 | staff_signature_url | nvarchar(1000) | Y |  |  |
| 7 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 8 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 9 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 10 | update_by | nvarchar(25) | Y |  |  |
| 11 | update_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 13 | is_supervisor | bit | Y |  |  |
| 14 | is_section_manager | bit | Y |  |  |
| 15 | staff_signature_name_th | nvarchar(200) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_staff_signature | CLUSTERED | PK | staff_signature_id |  | 0/32/0/0 |

<a id="t_lims_test_group"></a>
#### t_lims_test_group

Rows: **0** · Size: 0 KB · Created: 2022-01-19 14:13:37 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | test_group_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | test_group_code | nvarchar(50) | Y |  |  |
| 3 | test_group_name | nvarchar(100) | Y |  |  |
| 4 | test_group_process | nvarchar(100) | Y |  |  |
| 5 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 6 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_test_group | CLUSTERED | PK | test_group_id |  | 0/0/0/0 |

<a id="t_lims_uom"></a>
#### t_lims_uom

Rows: **9** · Size: 72 KB · Created: 2021-08-11 16:40:17 · Modified: 2024-12-03 15:12:30

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | uom_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | category_id | uniqueidentifier | Y | FK→t_wms_category.category_id |  |
| 3 | uom_code | nvarchar(50) | Y |  |  |
| 4 | uom_name | nvarchar(50) | Y |  |  |
| 5 | description | nvarchar(200) | Y |  | Description. |
| 6 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 7 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM'); User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_uom | CLUSTERED | PK | uom_id |  | 672/158/0/0 |

Referenced by: `t_lims_transaction`(uom_id)

<a id="t_lims_upload_document"></a>
#### t_lims_upload_document

Rows: **23** · Size: 72 KB · Created: 2024-11-04 08:42:15 · Modified: 2024-11-04 08:42:15

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | document_file_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | document_file_name | nvarchar(256) | Y |  |  |
| 3 | document_file_path | nvarchar(1024) | Y |  |  |
| 4 | remark | nvarchar(200) | Y |  |  |
| 5 | create_by | nvarchar(25) | Y |  |  |
| 6 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_upload_document | CLUSTERED | PK | document_file_id |  | 0/0/0/0 |

<a id="t_lims_validation_data"></a>
#### t_lims_validation_data

Rows: **0** · Size: 0 KB · Created: 2024-07-01 15:22:13 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | validation_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_master_id | uniqueidentifier | N |  | DEFAULT (newid()); Primary Key Identifier. (GUID) |
| 3 | wh_id | nvarchar(25) | N |  | Warehouse ID |
| 4 | item_master_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 5 | item_number | nvarchar(50) | Y |  |  |
| 6 | description | nvarchar(50) | Y |  |  |
| 7 | manage_method_item_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 8 | analysis_method_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 9 | test_item_name | nvarchar(100) | Y |  |  |
| 10 | test_method_name | nvarchar(100) | Y |  |  |
| 11 | analysis_group | nvarchar(50) | Y |  |  |
| 12 | prefix_limit_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 13 | prefix_limit | nvarchar(50) | Y |  |  |
| 14 | frequency_type | nvarchar(100) | Y |  |  |
| 15 | standard_result | nvarchar(50) | Y |  |  |
| 16 | standard_result_between | nvarchar(50) | Y |  |  |
| 17 | test_unit | nvarchar(50) | Y |  |  |
| 18 | test_days | int | N |  |  |
| 19 | result | nvarchar(50) | Y |  |  |
| 20 | validate_status | nvarchar(25) | Y |  |  |
| 21 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 22 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 23 | dummy_wh | nvarchar(50) | Y |  |  |
| 24 | dummy_item | nvarchar(50) | Y |  |  |
| 25 | validation_header_id | uniqueidentifier | Y |  | DEFAULT (newid()) |
| 26 | category_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 27 | item_category | nvarchar(50) | Y |  |  |
| 28 | sequence | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_validation_data | CLUSTERED | PK | validation_id |  | 0/1/0/0 |

<a id="t_lims_validation_header"></a>
#### t_lims_validation_header

Rows: **0** · Size: 0 KB · Created: 2024-07-01 15:22:13 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | validation_header_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_master_id | uniqueidentifier | N |  | DEFAULT (newid()); Primary Key Identifier. (GUID) |
| 3 | wh_id | nvarchar(25) | N |  | Warehouse ID |
| 4 | item_master_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 5 | item_number | nvarchar(50) | Y |  |  |
| 6 | description | nvarchar(50) | Y |  |  |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | category_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 10 | item_category | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_validation_header | CLUSTERED | PK | validation_header_id |  | 0/3/0/0 |

<a id="t_lims_worker_per_day"></a>
#### t_lims_worker_per_day

Rows: **4** · Size: 72 KB · Created: 2023-03-10 09:07:34 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | worker_per_day_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | work_date | date | Y |  |  |
| 3 | lab | nvarchar(50) | Y |  |  |
| 4 | ajt_worker | int | Y |  |  |
| 5 | sub_worker | int | Y |  |  |
| 6 | total_worker | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_worker_per_day | CLUSTERED | PK | worker_per_day_id |  | 0/0/0/0 |

### Module: LIMS - RM lab results

<a id="t_lims_lab_chemical_brix"></a>
#### t_lims_lab_chemical_brix

Rows: **388** · Size: 136 KB · Created: 2022-03-03 15:02:02 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | brix_percent_value | float | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_brix | CLUSTERED | PK | chemical_lab_id |  | 0/26/0/5 |

<a id="t_lims_lab_chemical_dry_basis"></a>
#### t_lims_lab_chemical_dry_basis

Rows: **33** · Size: 72 KB · Created: 2022-08-04 14:27:06 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | db_receiver_no | nvarchar(50) | Y |  |  |
| 12 | db_receiver_weight | float | Y |  |  |
| 13 | db_receiver_weight_before | float | Y |  |  |
| 14 | db_receiver_weight_after | float | Y |  |  |
| 15 | db_percent_value | float | Y |  |  |
| 16 | db_dry_basis | float | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_dry_basis | CLUSTERED | PK | chemical_lab_id |  | 0/26/0/5 |

<a id="t_lims_lab_chemical_fat"></a>
#### t_lims_lab_chemical_fat

Rows: **0** · Size: 0 KB · Created: 2022-02-24 12:15:26 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | fat_receiver_no | nvarchar(50) | Y |  |  |
| 12 | fat_receiver_weight | float | Y |  |  |
| 13 | fat_receiver_weight_before | float | Y |  |  |
| 14 | fat_receiver_weight_after | float | Y |  |  |
| 15 | fat_percent_value | float | Y |  |  |
| 16 | fat_beaker_no | nvarchar(50) | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_fat | CLUSTERED | PK | chemical_lab_id |  | 0/26/0/5 |

<a id="t_lims_lab_chemical_islb"></a>
#### t_lims_lab_chemical_islb

Rows: **77** · Size: 200 KB · Created: 2022-03-03 10:10:17 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | islb_crusible_no | nvarchar(50) | Y |  |  |
| 12 | islb_sample_weight | float | Y |  |  |
| 13 | islb_weight_before | float | Y |  |  |
| 14 | islb_weight_after | float | Y |  |  |
| 15 | islb_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_islb | CLUSTERED | PK | chemical_lab_id |  | 0/26/0/5 |

<a id="t_lims_lab_chemical_kf"></a>
#### t_lims_lab_chemical_kf

Rows: **645** · Size: 328 KB · Created: 2022-03-03 15:03:45 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | kf_weight_1 | float | Y |  |  |
| 12 | kf_weight_2 | float | Y |  |  |
| 13 | kf_h2o_1 | float | Y |  |  |
| 14 | kf_h2o_2 | float | Y |  |  |
| 15 | kf_h2o_avg | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_kf | CLUSTERED | PK | chemical_lab_id |  | 0/26/0/5 |

<a id="t_lims_lab_chemical_lod"></a>
#### t_lims_lab_chemical_lod

Rows: **8,653** · Size: 3,208 KB · Created: 2022-02-23 10:55:16 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | lod_receiver_no | nvarchar(50) | Y |  |  |
| 12 | lod_receiver_weight | float | Y |  |  |
| 13 | lod_receiver_weight_before | float | Y |  |  |
| 14 | lod_receiver_weight_after | float | Y |  |  |
| 15 | lod_percent_value | float | Y |  |  |
| 21 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical | CLUSTERED | PK | chemical_lab_id |  | 8/34/0/13 |

<a id="t_lims_lab_chemical_moisture"></a>
#### t_lims_lab_chemical_moisture

Rows: **0** · Size: 0 KB · Created: 2026-09-01 15:04:08 · Modified: 2026-09-01 15:04:08

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | lod_receiver_no | nvarchar(50) | Y |  |  |
| 12 | lod_receiver_weight | float | Y |  |  |
| 13 | lod_receiver_weight_before | float | Y |  |  |
| 14 | lod_receiver_weight_after | float | Y |  |  |
| 15 | lod_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_moisture | CLUSTERED | PK | chemical_lab_id |  | 0/43/0/13 |

<a id="t_lims_lab_chemical_msg"></a>
#### t_lims_lab_chemical_msg

Rows: **0** · Size: 0 KB · Created: 2022-03-01 15:11:22 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | msg_sample | float | Y |  |  |
| 12 | msg_dilution | float | Y |  |  |
| 13 | msg_value_1 | float | Y |  |  |
| 14 | msg_value_2 | float | Y |  |  |
| 15 | msg_value_avg | float | Y |  |  |
| 16 | msg_percent_value | float | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_msg | CLUSTERED | PK | chemical_lab_id |  | 0/27/0/5 |

<a id="t_lims_lab_chemical_nacl"></a>
#### t_lims_lab_chemical_nacl

Rows: **1,228** · Size: 648 KB · Created: 2022-03-02 11:48:20 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | mfg_date | date | Y |  |  |
| 12 | code | nvarchar(50) | Y |  |  |
| 13 | nacl_sample | float | Y |  |  |
| 14 | nacl_dilution_vf | float | Y |  |  |
| 15 | nacl_dilution_pp | float | Y |  |  |
| 16 | nacl_agno3 | float | Y |  |  |
| 17 | nacl_percent_value | float | Y |  |  |
| 18 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 19 | nacl_concentration | float | Y |  |  |
| 20 | nacl_electrode | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_nacl | CLUSTERED | PK | chemical_lab_id |  | 0/28/0/5 |

<a id="t_lims_lab_chemical_ntg"></a>
#### t_lims_lab_chemical_ntg

Rows: **53** · Size: 200 KB · Created: 2022-03-02 15:34:36 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ntg_sample | float | Y |  |  |
| 12 | ntg_normality_h2so4 | float | Y |  |  |
| 13 | ntg_blank | float | Y |  |  |
| 14 | ntg_h2so4 | float | Y |  |  |
| 15 | ntg_percent_value | float | Y |  |  |
| 16 | ntg_ppm_value | float | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_ntg | CLUSTERED | PK | chemical_lab_id |  | 0/26/0/5 |

<a id="t_lims_lab_chemical_ph"></a>
#### t_lims_lab_chemical_ph

Rows: **453** · Size: 264 KB · Created: 2022-03-03 15:05:11 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ph_value_1 | float | Y |  |  |
| 12 | ph_value_2 | float | Y |  |  |
| 13 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 14 | temp_value_1 | float | Y |  |  |
| 15 | temp_value_2 | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_ph | CLUSTERED | PK | chemical_lab_id |  | 0/26/0/5 |

<a id="t_lims_lab_chemical_pt"></a>
#### t_lims_lab_chemical_pt

Rows: **388** · Size: 200 KB · Created: 2022-03-02 15:46:25 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | pt_sample | float | Y |  |  |
| 12 | pt_normality_h2so4 | float | Y |  |  |
| 13 | pt_blank | float | Y |  |  |
| 14 | pt_h2so4 | float | Y |  |  |
| 15 | pt_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_pt | CLUSTERED | PK | chemical_lab_id |  | 0/26/0/5 |

<a id="t_lims_lab_chemical_pt_ingredients"></a>
#### t_lims_lab_chemical_pt_ingredients

Rows: **33** · Size: 72 KB · Created: 2022-08-04 14:30:36 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | pti_sample | float | Y |  |  |
| 12 | pti_normality_h2so4 | float | Y |  |  |
| 13 | pti_blank | float | Y |  |  |
| 14 | pti_h2so4 | float | Y |  |  |
| 15 | pti_percent_value | float | Y |  |  |
| 16 | pti_dry_basis | float | Y |  |  |
| 17 | pti_ingredients | float | Y |  |  |
| 18 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_pt_ingredients | CLUSTERED | PK | chemical_lab_id |  | 0/26/0/5 |

<a id="t_lims_lab_chemical_sd"></a>
#### t_lims_lab_chemical_sd

Rows: **0** · Size: 0 KB · Created: 2022-03-03 13:53:12 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | sd_sample | float | Y |  |  |
| 12 | sd_dilution | float | Y |  |  |
| 13 | sd_concentration | float | Y |  |  |
| 14 | sd_hcl | float | Y |  |  |
| 15 | sd_percent_na2co3 | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_sd | CLUSTERED | PK | chemical_lab_id |  | 0/26/0/5 |

<a id="t_lims_lab_chemical_tsugar"></a>
#### t_lims_lab_chemical_tsugar

Rows: **0** · Size: 0 KB · Created: 2022-03-02 13:46:39 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | tsugar_temperature_before | float | Y |  |  |
| 12 | tsugar_temperature_after | float | Y |  |  |
| 13 | tsugar_sample | float | Y |  |  |
| 14 | tsugar_dilution | float | Y |  |  |
| 15 | tsugar_na2s2o3 | float | Y |  |  |
| 16 | tsugar_blank | float | Y |  |  |
| 17 | tsugar_mg_glucose | float | Y |  |  |
| 18 | tsugar_percent_value | float | Y |  |  |
| 19 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 20 | tsugar_dilution_2 | float | Y |  |  |
| 21 | tsugar_ml_tested_1 | float | Y |  |  |
| 22 | tsugar_ml_tested_2 | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_chemical_tsugar | CLUSTERED | PK | chemical_lab_id |  | 0/26/0/5 |

<a id="t_lims_lab_microbio_bacillus"></a>
#### t_lims_lab_microbio_bacillus

Rows: **8,059** · Size: 3,400 KB · Created: 2022-03-10 10:13:20 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | bcl_myp_colony_count_1 | float | Y |  |  |
| 12 | bcl_myp_colony_count_2 | float | Y |  |  |
| 13 | bcl_myp_use_colony_count_1 | float | Y |  |  |
| 14 | bcl_myp_use_colony_count_2 | float | Y |  |  |
| 15 | bcl_tsba_colony_count_1 | float | Y |  |  |
| 16 | bcl_tsba_colony_count_2 | float | Y |  |  |
| 17 | bcl_calculate_value_1 | float | Y |  |  |
| 18 | bcl_calculate_value_2 | float | Y |  |  |
| 19 | bcl_dilution | float | Y |  |  |
| 20 | bcl_interprete_value | nvarchar(20) | Y |  |  |
| 21 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_bacillus | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_c_perfringens_cfu"></a>
#### t_lims_lab_microbio_c_perfringens_cfu

Rows: **1,884** · Size: 968 KB · Created: 2022-03-10 13:41:40 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | cpfgc_colony_count_1 | float | Y |  |  |
| 12 | cpfgc_colony_count_2 | float | Y |  |  |
| 13 | cpfgc_dilution | float | Y |  |  |
| 14 | cpfgc_calculate_value | float | Y |  |  |
| 15 | cpfgc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 17 | cpfgc_colony_choose_1 | float | Y |  |  |
| 18 | cpfgc_colony_choose_2 | float | Y |  |  |
| 19 | cpfgc_colony_use_1 | float | Y |  |  |
| 20 | cpfgc_colony_use_2 | float | Y |  |  |
| 21 | cpfgc_calculate_value_1 | float | Y |  |  |
| 22 | cpfgc_calculate_value_2 | float | Y |  |  |
| 23 | cpfgc_sample | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_c_perfringens_cfu | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_c_perfringens_nd"></a>
#### t_lims_lab_microbio_c_perfringens_nd

Rows: **2,182** · Size: 840 KB · Created: 2022-03-10 13:41:54 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | cpfgn_colony_count_1 | float | Y |  |  |
| 12 | cpfgn_colony_count_2 | float | Y |  |  |
| 13 | cpfgn_dilution | float | Y |  |  |
| 14 | cpfgn_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_c_perfringens_nd | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_coliform_cfu"></a>
#### t_lims_lab_microbio_coliform_cfu

Rows: **882** · Size: 456 KB · Created: 2022-03-07 16:50:02 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | clfc_colony_count_1 | float | Y |  |  |
| 12 | clfc_colony_count_2 | float | Y |  |  |
| 13 | clfc_dilution | float | Y |  |  |
| 14 | clfc_calculate_value | float | Y |  |  |
| 15 | clfc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_coliform_cfu | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_coliform_mpn"></a>
#### t_lims_lab_microbio_coliform_mpn

Rows: **832** · Size: 392 KB · Created: 2022-03-07 16:52:26 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | clfm_positive_tube_1 | float | Y |  |  |
| 12 | clfm_positive_tube_2 | float | Y |  |  |
| 13 | clfm_positive_tube_3 | float | Y |  |  |
| 14 | clfm_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_coliform_mpn | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_coliform_nd"></a>
#### t_lims_lab_microbio_coliform_nd

Rows: **174** · Size: 200 KB · Created: 2022-03-07 16:54:20 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | clfn_colony_count_1 | float | Y |  |  |
| 12 | clfn_colony_count_2 | float | Y |  |  |
| 13 | clfn_dilution | float | Y |  |  |
| 15 | clfn_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_coliform_nd | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_ecoli_cfu"></a>
#### t_lims_lab_microbio_ecoli_cfu

Rows: **832** · Size: 392 KB · Created: 2022-03-09 10:03:41 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | eclc_colony_count_1 | float | Y |  |  |
| 12 | eclc_colony_count_2 | float | Y |  |  |
| 13 | eclc_dilution | float | Y |  |  |
| 14 | eclc_calculate_value | float | Y |  |  |
| 15 | eclc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_ecoli_cfu | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_ecoli_mpn"></a>
#### t_lims_lab_microbio_ecoli_mpn

Rows: **9,253** · Size: 3,080 KB · Created: 2022-03-09 10:05:38 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | eclm_positive_tube_1 | float | Y |  |  |
| 12 | eclm_positive_tube_2 | float | Y |  |  |
| 13 | eclm_positive_tube_3 | float | Y |  |  |
| 14 | eclm_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_ecoli_mpn | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_ecoli_nd"></a>
#### t_lims_lab_microbio_ecoli_nd

Rows: **0** · Size: 0 KB · Created: 2022-03-09 10:05:00 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ecln_colony_count_1 | float | Y |  |  |
| 12 | ecln_colony_count_2 | float | Y |  |  |
| 13 | ecln_dilution | float | Y |  |  |
| 14 | ecln_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_ecoli_nd | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_mold"></a>
#### t_lims_lab_microbio_mold

Rows: **52** · Size: 200 KB · Created: 2022-06-02 15:54:19 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | m_colony_count_1 | float | Y |  |  |
| 12 | m_colony_count_2 | float | Y |  |  |
| 13 | m_dilution | float | Y |  |  |
| 14 | m_calculate_value | float | Y |  |  |
| 15 | m_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_mold | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_mpn_standard"></a>
#### t_lims_lab_microbio_mpn_standard

Rows: **64** · Size: 72 KB · Created: 2022-03-08 15:19:42 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | mpn_id | uniqueidentifier | N | PK |  |
| 2 | pt1 | float | N |  |  |
| 3 | pt2 | float | N |  |  |
| 4 | pt3 | float | N |  |  |
| 5 | mpn | nvarchar(10) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_mpn_standard | CLUSTERED | PK | mpn_id |  | 0/0/0/0 |

<a id="t_lims_lab_microbio_s_aureus_cfu"></a>
#### t_lims_lab_microbio_s_aureus_cfu

Rows: **2,867** · Size: 1,160 KB · Created: 2022-03-09 13:03:49 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | sac_colony_count_1 | float | Y |  |  |
| 12 | sac_colony_count_2 | float | Y |  |  |
| 13 | sac_dilution | float | Y |  |  |
| 14 | sac_calculate_value | float | Y |  |  |
| 15 | sac_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 17 | sac_volume | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_s_aureus_cfu | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_s_aureus_nd"></a>
#### t_lims_lab_microbio_s_aureus_nd

Rows: **1,720** · Size: 712 KB · Created: 2022-03-09 13:05:14 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | san_colony_count_1 | float | Y |  |  |
| 12 | san_colony_count_2 | float | Y |  |  |
| 13 | san_dilution | float | Y |  |  |
| 14 | san_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_s_aureus_nd | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_salmonella"></a>
#### t_lims_lab_microbio_salmonella

Rows: **4,411** · Size: 1,480 KB · Created: 2022-03-10 13:43:54 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | smnl_interprete_value | nvarchar(20) | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_salmonella | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_tpc"></a>
#### t_lims_lab_microbio_tpc

Rows: **11,642** · Size: 4,104 KB · Created: 2022-03-07 14:26:22 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | tpc_colony_count_1 | float | Y |  |  |
| 12 | tpc_colony_count_2 | float | Y |  |  |
| 13 | tpc_dilution | float | Y |  |  |
| 14 | tpc_calculate_value | float | Y |  |  |
| 15 | tpc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_tpc | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_tpc_swab"></a>
#### t_lims_lab_microbio_tpc_swab

Rows: **0** · Size: 0 KB · Created: 2022-03-07 14:26:38 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | tpcs_colony_count_1 | float | Y |  |  |
| 12 | tpcs_colony_count_2 | float | Y |  |  |
| 13 | tpcs_volume | float | Y |  |  |
| 14 | tpcs_dilution | float | Y |  |  |
| 15 | tpcs_calculate_value | float | Y |  |  |
| 16 | tpcs_interprete_value | nvarchar(20) | Y |  |  |
| 17 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_tpc_swab | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_yeast"></a>
#### t_lims_lab_microbio_yeast

Rows: **52** · Size: 200 KB · Created: 2022-03-07 14:26:38 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | y_colony_count_1 | float | Y |  |  |
| 12 | y_colony_count_2 | float | Y |  |  |
| 13 | y_dilution | float | Y |  |  |
| 14 | y_calculate_value | float | Y |  |  |
| 15 | y_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_yeast | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_microbio_yeast_mold"></a>
#### t_lims_lab_microbio_yeast_mold

Rows: **9,986** · Size: 3,528 KB · Created: 2022-06-02 15:53:24 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | ym_colony_count_1 | float | Y |  |  |
| 12 | ym_colony_count_2 | float | Y |  |  |
| 13 | ym_dilution | float | Y |  |  |
| 14 | ym_calculate_value | float | Y |  |  |
| 15 | ym_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_microbio_yeast_mold | CLUSTERED | PK | microbio_lab_id |  | 0/25/0/5 |

<a id="t_lims_lab_packing_inspection"></a>
#### t_lims_lab_packing_inspection

Rows: **72,579** · Size: 22,408 KB · Created: 2022-04-01 13:32:46 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | packing_lab_id | uniqueidentifier | N | PK |  |
| 2 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 3 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 4 | item_rm_code | nvarchar(50) | Y |  |  |
| 5 | item_rm_name | nvarchar(500) | Y |  |  |
| 6 | lot_number | nvarchar(50) | Y |  |  |
| 7 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 8 | receive_date | date | Y |  |  |
| 9 | test_by | nvarchar(50) | Y |  |  |
| 10 | test_date | datetime | Y |  |  |
| 11 | remark | nvarchar(500) | Y |  |  |
| 12 | packing_result | nvarchar(10) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_packing_inspection | CLUSTERED | PK | packing_lab_id |  | 0/24/0/5 |

<a id="t_lims_lab_packing_inspection_detail"></a>
#### t_lims_lab_packing_inspection_detail

Rows: **82,791** · Size: 45,384 KB · Created: 2024-12-02 09:00:53 · Modified: 2025-05-16 13:54:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | packing_inspection_detail_id | uniqueidentifier | N | PK |  |
| 2 | item_rm_code | nvarchar(50) | Y |  |  |
| 3 | lot_number | nvarchar(50) | Y |  |  |
| 4 | box_id | nvarchar(512) | Y |  |  |
| 5 | dimension_width | nvarchar(20) | Y |  |  |
| 6 | dimension_length | nvarchar(20) | Y |  |  |
| 7 | dimension_height | nvarchar(20) | Y |  |  |
| 8 | dimension_pitch_range | nvarchar(20) | Y |  |  |
| 9 | dimension_conclusion | nvarchar(20) | Y |  |  |
| 10 | art_work | nvarchar(20) | Y |  |  |
| 11 | printing_quality | nvarchar(20) | Y |  |  |
| 12 | joint | nvarchar(20) | Y |  |  |
| 13 | conformity_box | nvarchar(20) | Y |  |  |
| 14 | thinkness_roll_1 | nvarchar(20) | Y |  |  |
| 15 | thinkness_roll_2 | nvarchar(20) | Y |  |  |
| 16 | thinkness_roll_3 | nvarchar(20) | Y |  |  |
| 17 | thinkness_roll_average | nvarchar(20) | Y |  |  |
| 18 | thinkness_roll_gauge_no | nvarchar(20) | Y |  |  |
| 19 | thinkness_bag_front_1 | nvarchar(20) | Y |  |  |
| 20 | thinkness_bag_front_2 | nvarchar(20) | Y |  |  |
| 21 | thinkness_bag_front_3 | nvarchar(20) | Y |  |  |
| 22 | thinkness_bag_front_average | nvarchar(20) | Y |  |  |
| 23 | thinkness_bag_back_1 | nvarchar(20) | Y |  |  |
| 24 | thinkness_bag_back_2 | nvarchar(20) | Y |  |  |
| 25 | thinkness_bag_back_3 | nvarchar(20) | Y |  |  |
| 26 | thinkness_bag_back_average | nvarchar(20) | Y |  |  |
| 27 | thinkness_bag_gauge_no | nvarchar(20) | Y |  |  |
| 28 | shade_of_paper_color | nvarchar(20) | Y |  |  |
| 29 | appearance | nvarchar(20) | Y |  |  |
| 30 | lamination | nvarchar(20) | Y |  |  |
| 31 | seal | nvarchar(20) | Y |  |  |
| 32 | die_cut_style | nvarchar(20) | Y |  |  |
| 33 | paper_quality | nvarchar(20) | Y |  |  |
| 34 | score_line | nvarchar(20) | Y |  |  |
| 35 | assembled_bag | nvarchar(20) | Y |  |  |
| 36 | sealing_strength_left_top | nvarchar(20) | Y |  |  |
| 37 | sealing_strength_left_bottom | nvarchar(20) | Y |  |  |
| 38 | sealing_strength_left_min | nvarchar(20) | Y |  |  |
| 39 | sealing_strength_right_top | nvarchar(20) | Y |  |  |
| 40 | sealing_strength_right_bottom | nvarchar(20) | Y |  |  |
| 41 | sealing_strength_right_min | nvarchar(20) | Y |  |  |
| 42 | sealing_strength_bottom_left | nvarchar(20) | Y |  |  |
| 43 | sealing_strength_bottom_right | nvarchar(20) | Y |  |  |
| 44 | sealing_strength_bottom_min | nvarchar(20) | Y |  |  |
| 45 | sealing_strength_heat_seal_strength_no | nvarchar(20) | Y |  |  |
| 46 | test_by | nvarchar(20) | Y |  |  |
| 47 | remark | nvarchar(500) | Y |  |  |
| 48 | import_by | nvarchar(20) | Y |  |  |
| 49 | import_date | datetime | Y |  |  |
| 50 | dimension_long_ts | nvarchar(20) | Y |  |  |
| 51 | dimension_long_ts_cal | nvarchar(20) | Y |  |  |
| 52 | dimension_wide_ts | nvarchar(20) | Y |  |  |
| 53 | dimension_wide_ts_cal | nvarchar(20) | Y |  |  |
| 54 | dimension_high_ts | nvarchar(20) | Y |  |  |
| 55 | dimension_high_ts_cal | nvarchar(20) | Y |  |  |
| 56 | dimension_long_up | nvarchar(20) | Y |  |  |
| 57 | dimension_wide_up | nvarchar(20) | Y |  |  |
| 58 | dimension_high_up | nvarchar(20) | Y |  |  |
| 59 | dimension_high_up_cal | nvarchar(20) | Y |  |  |
| 60 | dimension_long_cube | nvarchar(20) | Y |  |  |
| 61 | dimension_long_cube_cal | nvarchar(20) | Y |  |  |
| 62 | dimension_wide_cube | nvarchar(20) | Y |  |  |
| 63 | dimension_wide_cube_cal | nvarchar(20) | Y |  |  |
| 64 | dimension_high_cube | nvarchar(20) | Y |  |  |
| 65 | dimension_high_cube_cal | nvarchar(20) | Y |  |  |
| 66 | dimension_gusset_left | nvarchar(20) | Y |  |  |
| 67 | dimension_gusset_right | nvarchar(20) | Y |  |  |
| 68 | dimension_long_mm | nvarchar(20) | Y |  |  |
| 69 | dimension_wide_mm | nvarchar(20) | Y |  |  |
| 70 | dimension_high_mm | nvarchar(20) | Y |  |  |
| 71 | dimension_long_cm | nvarchar(20) | Y |  |  |
| 72 | dimension_wide_cm | nvarchar(20) | Y |  |  |
| 73 | dimension_wide_inch | nvarchar(20) | Y |  |  |
| 74 | dimension_high_inch | nvarchar(20) | Y |  |  |
| 75 | dimension_wide_paper_bag | nvarchar(20) | Y |  |  |
| 76 | dimension_long_paper_bag | nvarchar(20) | Y |  |  |
| 77 | dimension_wide_pe_bag | nvarchar(20) | Y |  |  |
| 78 | dimension_long_pe_bag | nvarchar(20) | Y |  |  |
| 79 | dimension_left | nvarchar(20) | Y |  |  |
| 80 | dimension_right | nvarchar(20) | Y |  |  |
| 81 | dimension_wide_quick_meal | nvarchar(20) | Y |  |  |
| 82 | dimension_long_quick_meal | nvarchar(20) | Y |  |  |
| 83 | dimension_high_quick_meal | nvarchar(20) | Y |  |  |
| 84 | dimension_high_quick_meal_cal | nvarchar(20) | Y |  |  |
| 85 | sealing_strength_side_left | nvarchar(20) | Y |  |  |
| 86 | sealing_strength_side_right | nvarchar(20) | Y |  |  |
| 87 | sealing_strength_side_min | nvarchar(20) | Y |  |  |
| 88 | sealing_strength_bottom_front | nvarchar(20) | Y |  |  |
| 89 | sealing_strength_bottom_back | nvarchar(20) | Y |  |  |
| 90 | sealing_strength_bottom_fb_min | nvarchar(20) | Y |  |  |
| 91 | sealing_strength_venting_seal_right | nvarchar(20) | Y |  |  |
| 92 | sealing_strength_venting_seal_min | nvarchar(20) | Y |  |  |
| 93 | sealing_strength_heat_seal_strength_no_2 | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_packing_inspection_detail | CLUSTERED | PK | packing_inspection_detail_id |  | 0/4/0/0 |

<a id="t_lims_lab_sensory"></a>
#### t_lims_lab_sensory

Rows: **76,688** · Size: 37,064 KB · Created: 2022-04-26 17:16:48 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_sensory | CLUSTERED | PK | sensory_lab_id |  | 0/34/0/5 |

<a id="t_lims_lab_sensory_appearance"></a>
#### t_lims_lab_sensory_appearance

Rows: **150** · Size: 136 KB · Created: 2022-06-07 13:10:20 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_sensory_appearance | CLUSTERED | PK | sensory_lab_id |  | 0/24/0/5 |

<a id="t_lims_lab_sensory_checklist"></a>
#### t_lims_lab_sensory_checklist

Rows: **243** · Size: 200 KB · Created: 2022-02-24 15:31:47 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_checklist_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_rm_code | nvarchar(50) | Y |  |  |
| 3 | inspection_appearance_dry | bit | Y |  |  |
| 4 | inspection_appearance_moist | bit | Y |  |  |
| 5 | inspection_color_weaker | bit | Y |  |  |
| 6 | inspection_color_darker | bit | Y |  |  |
| 7 | inspection_odour_weaker | bit | Y |  |  |
| 8 | inspection_odour_darker | bit | Y |  |  |
| 9 | inspection_taste_weaker | bit | Y |  |  |
| 10 | inspection_taste_darker | bit | Y |  |  |
| 11 | solution_appearance_liquid | bit | Y |  |  |
| 12 | solution_appearance_concentrated | bit | Y |  |  |
| 13 | solution_color_weaker | bit | Y |  |  |
| 14 | solution_color_darker | bit | Y |  |  |
| 15 | solution_odour_weaker | bit | Y |  |  |
| 16 | solution_odour_darker | bit | Y |  |  |
| 17 | solution_taste_weaker | bit | Y |  |  |
| 18 | solution_taste_darker | bit | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_sensory_checklist | CLUSTERED | PK | sensory_checklist_id |  | 0/0/0/0 |

<a id="t_lims_lab_sensory_color"></a>
#### t_lims_lab_sensory_color

Rows: **3,372** · Size: 968 KB · Created: 2022-05-16 09:59:15 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_result_value | nvarchar(20) | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_sensory_color | CLUSTERED | PK | sensory_lab_id |  | 0/24/0/5 |

<a id="t_lims_lab_sensory_color_a"></a>
#### t_lims_lab_sensory_color_a

Rows: **1,942** · Size: 840 KB · Created: 2022-05-16 10:20:08 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_a_value_1 | float | Y |  |  |
| 12 | color_a_value_2 | float | Y |  |  |
| 13 | color_a_value_avg | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_sensory_color_a | CLUSTERED | PK | sensory_lab_id |  | 0/24/0/5 |

<a id="t_lims_lab_sensory_color_b"></a>
#### t_lims_lab_sensory_color_b

Rows: **1,942** · Size: 840 KB · Created: 2022-05-16 10:21:15 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_b_value_1 | float | Y |  |  |
| 12 | color_b_value_2 | float | Y |  |  |
| 13 | color_b_value_avg | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_sensory_color_b | CLUSTERED | PK | sensory_lab_id |  | 0/24/0/5 |

<a id="t_lims_lab_sensory_color_l"></a>
#### t_lims_lab_sensory_color_l

Rows: **2,222** · Size: 968 KB · Created: 2022-05-16 10:10:01 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(15) | Y |  |  |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | color_l_value_1 | float | Y |  |  |
| 12 | color_l_value_2 | float | Y |  |  |
| 13 | color_l_value_avg | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_sensory_color_l | CLUSTERED | PK | sensory_lab_id |  | 0/24/0/5 |

<a id="t_lims_lab_sensory_flavor"></a>
#### t_lims_lab_sensory_flavor

Rows: **150** · Size: 136 KB · Created: 2022-06-07 13:08:33 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_sensory_flavor | CLUSTERED | PK | sensory_lab_id |  | 0/24/0/5 |

<a id="t_lims_lab_sensory_odour"></a>
#### t_lims_lab_sensory_odour

Rows: **150** · Size: 136 KB · Created: 2022-06-07 13:09:34 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | Y | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | item_rm_code | nvarchar(50) | Y |  |  |
| 4 | item_rm_name | nvarchar(500) | Y |  |  |
| 5 | lot_number | nvarchar(50) | Y |  |  |
| 6 | status | nvarchar(20) | Y |  | DEFAULT (N'NONE') |
| 7 | receive_date | date | Y |  |  |
| 8 | test_by | nvarchar(50) | Y |  |  |
| 9 | test_date | datetime | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | inspection_appearance_dry | float | Y |  |  |
| 12 | inspection_appearance_moist | float | Y |  |  |
| 13 | inspection_color_weaker | float | Y |  |  |
| 14 | inspection_color_darker | float | Y |  |  |
| 15 | inspection_odour_weaker | float | Y |  |  |
| 16 | inspection_odour_darker | float | Y |  |  |
| 17 | inspection_taste_weaker | float | Y |  |  |
| 18 | inspection_taste_darker | float | Y |  |  |
| 19 | solution_appearance_liquid | float | Y |  |  |
| 20 | solution_appearance_concentrated | float | Y |  |  |
| 21 | solution_color_weaker | float | Y |  |  |
| 22 | solution_color_darker | float | Y |  |  |
| 23 | solution_odour_weaker | float | Y |  |  |
| 24 | solution_odour_darker | float | Y |  |  |
| 25 | solution_taste_weaker | float | Y |  |  |
| 26 | solution_taste_darker | float | Y |  |  |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 29 | recheck_round | int | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_lab_sensory_odour | CLUSTERED | PK | sensory_lab_id |  | 0/24/0/5 |

### Module: LIMS - Receive / QAQC workflow

<a id="t_lims_inbound_receive"></a>
#### t_lims_inbound_receive

Rows: **37,078** · Size: 54,488 KB · Created: 2022-01-28 17:08:43 · Modified: 2026-07-15 15:17:04

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | receipt_detail_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_master_id | uniqueidentifier | Y |  |  |
| 3 | wh_id | nvarchar(40) | Y |  |  |
| 4 | supplier_id | uniqueidentifier | Y |  |  |
| 5 | supplier_code | nvarchar(50) | Y |  |  |
| 6 | inbound_order_number | nvarchar(50) | Y |  |  |
| 7 | item_master_id | uniqueidentifier | Y | FK→t_wms_item.item_master_id |  |
| 8 | item_number | nvarchar(50) | Y |  |  |
| 9 | qty_received | float | Y |  |  |
| 10 | uom_id | uniqueidentifier | Y |  |  |
| 11 | uom_code | nvarchar(50) | Y |  |  |
| 12 | lot_number | nvarchar(50) | Y |  |  |
| 13 | expiry_date | nvarchar(8) | Y |  |  |
| 14 | receive_date | date | Y |  |  |
| 15 | mfg_date | date | Y |  |  |
| 16 | external_lot | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 17 | appearance | bit | Y |  |  |
| 18 | contaminant | bit | Y |  |  |
| 19 | metal | bit | Y |  |  |
| 20 | remark | nvarchar(500) | Y |  |  |
| 21 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 22 | create_by | nvarchar(25) | N |  |  |
| 23 | update_date | datetime | Y |  | DEFAULT (getdate()) |
| 24 | update_by | nvarchar(25) | Y |  |  |
| 25 | approve_status | nvarchar(25) | Y |  |  |
| 26 | approve_by | nvarchar(25) | Y |  |  |
| 27 | approve_date | datetime | Y |  |  |
| 28 | approve_remark | nvarchar(500) | Y |  |  |
| 29 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 30 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 31 | supervisor_submit_date | datetime | Y |  |  |
| 32 | supervisor_submit_remark | nvarchar(500) | Y |  |  |
| 33 | qmr_review_status | nvarchar(25) | Y |  |  |
| 34 | qmr_review_by | nvarchar(25) | Y |  |  |
| 35 | qmr_review_date | datetime | Y |  |  |
| 36 | qmr_review_remark | nvarchar(500) | Y |  |  |
| 37 | ref_ex_lot | nvarchar(25) | Y |  |  |
| 38 | supplier_name | nvarchar(200) | Y |  | Supplier/vendor Name |
| 39 | item_rm_code | nvarchar(50) | Y |  |  |
| 40 | item_rm_name | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_inbound_receive | CLUSTERED | PK | receipt_detail_id |  | 1399/1854/82/285 |
| idx_lims_inbound_receive | NONCLUSTERED |  | receipt_detail_id,supervisor_submit_status,item_master_id,supplier_id,create_date |  | 8/141/0/277 |
| <Name of Missing Index, sysname,> | NONCLUSTERED |  | supplier_id,item_master_id,supervisor_submit_status | wh_master_id,wh_id,supplier_code,inbound_order_number,item_number,qty_received,uom_id,uom_code,lot_number,expiry_date,receive_date,mfg_date,external_lot,appearance,contaminant,metal,remark,create_date,create_by,update_date,update_by,approve_remark,supervisor_submit_by,supervisor_submit_date,supervisor_submit_remark,qmr_review_status,qmr_review_by,qmr_review_date,qmr_review_remark,ref_ex_lot | 379/137/0/277 |

Referenced by: `t_lims_qaqc_coa_parameter_test`(receipt_detail_id)

<a id="t_lims_inbound_receive_bulk"></a>
#### t_lims_inbound_receive_bulk

Rows: **13,295** · Size: 12,392 KB · Created: 2022-10-21 16:03:18 · Modified: 2026-07-15 15:17:03

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | receipt_detail_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_master_id | uniqueidentifier | Y |  |  |
| 3 | wh_id | nvarchar(40) | Y |  |  |
| 4 | supplier_id | uniqueidentifier | Y |  |  |
| 5 | supplier_code | nvarchar(50) | Y |  |  |
| 6 | inbound_order_number | nvarchar(50) | Y |  |  |
| 7 | wh_item_master_id | uniqueidentifier | Y |  | DEFAULT (newid()); Identifier. (GUID) |
| 8 | item_master_id | uniqueidentifier | Y | FK→t_wms_item.item_master_id |  |
| 9 | item_number | nvarchar(50) | Y |  |  |
| 10 | qty_received | float | Y |  |  |
| 11 | uom_id | uniqueidentifier | Y |  |  |
| 12 | uom_code | nvarchar(50) | Y |  |  |
| 13 | lot_number | nvarchar(50) | Y |  |  |
| 14 | expiry_date | nvarchar(8) | Y |  |  |
| 15 | receive_date | date | Y |  |  |
| 16 | mfg_date | date | Y |  |  |
| 17 | external_lot | nvarchar(50) | Y |  |  |
| 18 | appearance | bit | Y |  | DEFAULT ((0)) |
| 19 | contaminant | bit | Y |  | DEFAULT ((0)) |
| 20 | metal | bit | Y |  | DEFAULT ((0)) |
| 21 | remark | nvarchar(500) | Y |  |  |
| 22 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 23 | create_by | nvarchar(25) | N |  |  |
| 24 | update_date | datetime | Y |  | DEFAULT (getdate()) |
| 25 | update_by | nvarchar(25) | Y |  |  |
| 26 | approve_status | nvarchar(25) | Y |  |  |
| 27 | approve_by | nvarchar(25) | Y |  |  |
| 28 | approve_date | datetime | Y |  |  |
| 29 | approve_remark | nvarchar(500) | Y |  |  |
| 30 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 31 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 32 | supervisor_submit_date | datetime | Y |  |  |
| 33 | supervisor_submit_remark | nvarchar(500) | Y |  |  |
| 34 | qmr_review_status | nvarchar(25) | Y |  |  |
| 35 | qmr_review_by | nvarchar(25) | Y |  |  |
| 36 | qmr_review_date | datetime | Y |  |  |
| 37 | qmr_review_remark | nvarchar(500) | Y |  |  |
| 38 | ref_ex_lot | nvarchar(25) | Y |  |  |
| 39 | line | nvarchar(25) | Y |  |  |
| 40 | qr_scan_check | nvarchar(200) | Y |  |  |
| 49 | shift | nvarchar(10) | Y |  |  |
| 50 | bag_qty | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_inbound_receive_bulk | CLUSTERED | PK | receipt_detail_id |  | 2623/1055/12/195 |
| idx_inbound_receive_bulk_wh_master_id | NONCLUSTERED |  | wh_master_id |  | 0/0/0/158 |
| idx_inbound_receive_bulk_item_master_id | NONCLUSTERED |  | item_master_id |  | 5/21/0/158 |
| idx_inbound_receive_bulk_approve_status | NONCLUSTERED |  | approve_status |  | 24/18/0/193 |
| idx_inbound_receive_bulk_receipt_detail_id | NONCLUSTERED |  | receipt_detail_id |  | 2/1/0/158 |

Referenced by: `t_lims_qaqc_process_control_bulk_test`(receipt_detail_id)

<a id="t_lims_inbound_receive_fg"></a>
#### t_lims_inbound_receive_fg

Rows: **51,132** · Size: 87,520 KB · Created: 2022-10-21 16:04:16 · Modified: 2025-09-17 13:45:23

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | receipt_detail_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_master_id | uniqueidentifier | Y |  |  |
| 3 | wh_id | nvarchar(40) | Y |  |  |
| 4 | supplier_id | uniqueidentifier | Y |  |  |
| 5 | supplier_code | nvarchar(50) | Y |  |  |
| 6 | inbound_order_number | nvarchar(50) | Y |  |  |
| 7 | wh_item_master_id | uniqueidentifier | Y |  | DEFAULT (newid()); Identifier. (GUID) |
| 8 | item_master_id | uniqueidentifier | Y | FK→t_wms_item.item_master_id |  |
| 9 | item_number | nvarchar(50) | Y |  |  |
| 10 | qty_received | float | Y |  |  |
| 11 | uom_id | uniqueidentifier | Y |  |  |
| 12 | uom_code | nvarchar(50) | Y |  |  |
| 13 | lot_number | nvarchar(50) | Y |  |  |
| 14 | expiry_date | nvarchar(8) | Y |  |  |
| 15 | receive_date | date | Y |  |  |
| 16 | mfg_date | date | Y |  |  |
| 17 | external_lot | nvarchar(50) | Y |  |  |
| 18 | appearance | bit | Y |  | DEFAULT ((0)) |
| 19 | contaminant | bit | Y |  | DEFAULT ((0)) |
| 20 | metal | bit | Y |  | DEFAULT ((0)) |
| 21 | remark | nvarchar(500) | Y |  |  |
| 22 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 23 | create_by | nvarchar(25) | N |  |  |
| 24 | update_date | datetime | Y |  | DEFAULT (getdate()) |
| 25 | update_by | nvarchar(25) | Y |  |  |
| 26 | approve_status | nvarchar(25) | Y |  |  |
| 27 | approve_by | nvarchar(25) | Y |  |  |
| 28 | approve_date | datetime | Y |  |  |
| 29 | approve_remark | nvarchar(500) | Y |  |  |
| 30 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 31 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 32 | supervisor_submit_date | datetime | Y |  |  |
| 33 | supervisor_submit_remark | nvarchar(500) | Y |  |  |
| 34 | qmr_review_status | nvarchar(25) | Y |  |  |
| 35 | qmr_review_by | nvarchar(25) | Y |  |  |
| 36 | qmr_review_date | datetime | Y |  |  |
| 37 | qmr_review_remark | nvarchar(500) | Y |  |  |
| 38 | ref_ex_lot | nvarchar(25) | Y |  |  |
| 39 | line | nvarchar(25) | Y |  |  |
| 40 | qr_scan_check | nvarchar(200) | Y |  |  |
| 41 | bulk_wh_item_master_id | uniqueidentifier | Y |  | DEFAULT (newid()); Identifier. (GUID) |
| 42 | bulk_item_master_id | uniqueidentifier | Y |  |  |
| 43 | bulk_item_number | nvarchar(50) | Y |  |  |
| 44 | bulk_item_description | nvarchar(500) | Y |  |  |
| 45 | bulk_lot_number | nvarchar(50) | Y |  |  |
| 46 | bulk_receipt_detail_id | uniqueidentifier | Y |  |  |
| 47 | packing_machine_id | uniqueidentifier | Y |  |  |
| 48 | packing_machine_code | nvarchar(100) | Y |  |  |
| 49 | shift | nvarchar(10) | Y |  |  |
| 50 | keep_time | nvarchar(10) | Y |  |  |
| 59 | special_date_remark | nvarchar(10) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_inbound_receive_fg | CLUSTERED | PK | receipt_detail_id |  | 1376/950/70/193 |
| <Name of Missing Index, sysname,> | NONCLUSTERED |  | item_master_id | wh_id,inbound_order_number,item_number,qty_received,lot_number,expiry_date,receive_date,mfg_date,line,bulk_lot_number,packing_machine_code,shift,keep_time | 207/1/0/158 |
| _dta_index_t_lims_inbound_receive_fg_5_282588195__K26_K8_K1_2_3_6_9_10_11_12_13_14_15_16_17_18_19_20_21_22_23_24_25_30_31_32_ | NONCLUSTERED |  | approve_status,item_master_id,receipt_detail_id | wh_master_id,wh_id,inbound_order_number,item_number,qty_received,uom_id,uom_code,lot_number,expiry_date,receive_date,mfg_date,external_lot,appearance,contaminant,metal,remark,create_date,create_by,update_date,update_by,supervisor_submit_status,supervisor_submit_by,supervisor_submit_date,qmr_review_status,qmr_review_by,qmr_review_date,qmr_review_remark,ref_ex_lot,shift | 22/51/0/193 |
| _dta_index_t_lims_inbound_receive_fg_5_282588195__K8_K1_K13_15_28_36 | NONCLUSTERED |  | item_master_id,receipt_detail_id,lot_number | receive_date,approve_date,qmr_review_date | 24/27/0/158 |

Referenced by: `t_lims_qaqc_process_control_fg_test`(receipt_detail_id)

<a id="t_lims_interface_fg_to_wms"></a>
#### t_lims_interface_fg_to_wms

Rows: **22,638** · Size: 6,024 KB · Created: 2023-01-30 10:36:09 · Modified: 2023-01-30 10:36:09 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | MTPRL_iRunning | int | N |  | IDENTITY |
| 2 | MTPRL_dReleasing_Date | datetime | Y |  |  |
| 3 | MTPD_cCode | nvarchar(20) | Y |  |  |
| 4 | MTPD_cName | nvarchar(200) | Y |  |  |
| 5 | MTPD_cType | nvarchar(5) | Y |  |  |
| 6 | BTP1_cCode | nvarchar(50) | Y |  |  |
| 7 | MTPSR_dProduct_Date | datetime | Y |  |  |
| 8 | MTPSR_cLotNo | nvarchar(20) | Y |  |  |
| 9 | MTPSR_iQTY | int | Y |  |  |
| 10 | MTPSR_cUnit | nvarchar(50) | Y |  |  |
| 11 | MTPA_cFinalCon | nvarchar(10) | Y |  |  |
| 12 | MTPTR_cConclusion | nvarchar(10) | Y |  |  |
| 13 | MTPRL_cStatus | nvarchar(10) | Y |  |  |
| 14 | MTPRL_cFinalConclusion | nvarchar(20) | Y |  |  |
| 15 | MTPRL_cRemark | nvarchar(250) | Y |  |  |
| 16 | MTPSR_cTypeRelease | char(1) | Y |  |  |
| 17 | MTPRL_cCreate_By | nvarchar(30) | Y |  |  |
| 18 | MTPRL_dCreate_Date | datetime | Y |  |  |
| 19 | MTPRL_dCreate_Time | datetime | Y |  |  |
| 20 | MTPRL_cLastUpdate_By | nvarchar(30) | Y |  |  |
| 21 | MTPRL_dLastUpdate_Date | datetime | Y |  |  |
| 22 | MTPRL_dLastUpdate_Time | datetime | Y |  |  |

<a id="t_lims_qaqc_analysis_test"></a>
#### t_lims_qaqc_analysis_test

Rows: **196,962** · Size: 121,568 KB · Created: 2022-05-23 12:02:33 · Modified: 2025-09-17 13:45:23

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | analysis_test_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_id | uniqueidentifier | N | FK→t_lims_qaqc_scan.qaqc_scan_id |  |
| 3 | manage_method_item_id | uniqueidentifier | N | FK→t_lims_manage_method_item.manage_method_item_id | DEFAULT (newid()) |
| 4 | result | nvarchar(50) | N |  |  |
| 5 | result_between | nvarchar(50) | Y |  |  |
| 6 | remark | nvarchar(500) | Y |  |  |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 12 | ref_analysis_test_id | uniqueidentifier | Y |  |  |
| 13 | is_tester_submit | bit | Y |  |  |
| 14 | is_tester_submit_by | nvarchar(50) | Y |  |  |
| 15 | is_tester_submit_date | datetime | Y |  |  |
| 16 | is_reviewer_submit | bit | Y |  |  |
| 17 | is_reviewer_submit_by | nvarchar(50) | Y |  |  |
| 18 | is_reviewer_submit_date | datetime | Y |  |  |
| 19 | is_supervisor_submit | bit | Y |  |  |
| 20 | is_supervisor_submit_by | nvarchar(50) | Y |  |  |
| 21 | is_supervisor_submit_date | datetime | Y |  |  |
| 22 | is_tester_submit_remark | varchar(500) | Y |  |  |
| 23 | is_reviewer_submit_remark | varchar(500) | Y |  |  |
| 24 | is_supervisor_submit_remark | varchar(500) | Y |  |  |
| 25 | is_supervisor_submit_status | nvarchar(50) | Y |  |  |
| 26 | standard_result | nvarchar(50) | Y |  |  |
| 27 | standard_result_between | nvarchar(50) | Y |  |  |
| 28 | prefix_limit | nvarchar(50) | Y |  |  |
| 29 | frequency_type | nvarchar(100) | Y |  |  |
| 30 | test_unit | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_analysis_test | CLUSTERED | PK | analysis_test_id |  | 443/46/319/435 |
| index_name | NONCLUSTERED |  | qaqc_scan_id,is_supervisor_submit_status,is_tester_submit,is_reviewer_submit,is_supervisor_submit |  | 522/1866/0/435 |
| idx_lims_qaqc_analysis_test | NONCLUSTERED |  | qaqc_scan_id |  | 3/0/0/435 |
| _dta_index_t_lims_qaqc_analysis_test_5_993542723__K2_21 | NONCLUSTERED |  | qaqc_scan_id | is_supervisor_submit_date | 21/0/0/435 |

<a id="t_lims_qaqc_analysis_test_bulk"></a>
#### t_lims_qaqc_analysis_test_bulk

Rows: **128,139** · Size: 58,320 KB · Created: 2022-11-17 12:10:56 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | analysis_test_bulk_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_bulk_id | uniqueidentifier | N | FK→t_lims_qaqc_scan_bulk.qaqc_scan_bulk_id |  |
| 3 | manage_method_item_id | uniqueidentifier | N | FK→t_lims_manage_method_item.manage_method_item_id | DEFAULT (newid()) |
| 4 | result | nvarchar(50) | N |  |  |
| 5 | result_between | nvarchar(50) | Y |  |  |
| 6 | remark | nvarchar(500) | Y |  |  |
| 7 | create_by | nvarchar(25) | N |  |  |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  |  |
| 12 | ref_analysis_test_bulk_id | uniqueidentifier | Y |  |  |
| 13 | is_tester_submit | bit | Y |  |  |
| 14 | is_tester_submit_by | nvarchar(50) | Y |  |  |
| 15 | is_tester_submit_date | datetime | Y |  |  |
| 16 | is_reviewer_submit | bit | Y |  |  |
| 17 | is_reviewer_submit_by | nvarchar(50) | Y |  |  |
| 18 | is_reviewer_submit_date | datetime | Y |  |  |
| 19 | is_supervisor_submit | bit | Y |  |  |
| 20 | is_supervisor_submit_by | nvarchar(50) | Y |  |  |
| 21 | is_supervisor_submit_date | datetime | Y |  |  |
| 22 | is_tester_submit_remark | varchar(500) | Y |  |  |
| 23 | is_reviewer_submit_remark | varchar(500) | Y |  |  |
| 24 | is_supervisor_submit_remark | varchar(500) | Y |  |  |
| 25 | is_supervisor_submit_status | nvarchar(50) | Y |  |  |
| 26 | standard_result | nvarchar(50) | Y |  |  |
| 27 | standard_result_between | nvarchar(50) | Y |  |  |
| 28 | prefix_limit | nvarchar(50) | Y |  |  |
| 29 | frequency_type | nvarchar(100) | Y |  |  |
| 30 | test_unit | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_analysis_test_bulk | CLUSTERED | PK | analysis_test_bulk_id |  | 321/736/172/339 |
| index_qaqc_scan_bulk_id | NONCLUSTERED |  | qaqc_scan_bulk_id |  | 189/0/0/339 |

<a id="t_lims_qaqc_analysis_test_fg"></a>
#### t_lims_qaqc_analysis_test_fg

Rows: **67,502** · Size: 52,072 KB · Created: 2022-12-13 13:02:29 · Modified: 2025-09-02 11:06:41

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | analysis_test_fg_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_fg_id | uniqueidentifier | N | FK→t_lims_qaqc_scan_fg.qaqc_scan_fg_id |  |
| 3 | manage_method_item_id | uniqueidentifier | N | FK→t_lims_manage_method_item.manage_method_item_id | DEFAULT (newid()) |
| 4 | result | nvarchar(50) | N |  |  |
| 5 | result_between | nvarchar(50) | Y |  |  |
| 6 | remark | nvarchar(500) | Y |  |  |
| 7 | create_by | nvarchar(25) | N |  |  |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  |  |
| 12 | ref_analysis_test_fg_id | uniqueidentifier | Y |  |  |
| 13 | is_tester_submit | bit | Y |  |  |
| 14 | is_tester_submit_by | nvarchar(50) | Y |  |  |
| 15 | is_tester_submit_date | datetime | Y |  |  |
| 16 | is_reviewer_submit | bit | Y |  |  |
| 17 | is_reviewer_submit_by | nvarchar(50) | Y |  |  |
| 18 | is_reviewer_submit_date | datetime | Y |  |  |
| 19 | is_supervisor_submit | bit | Y |  |  |
| 20 | is_supervisor_submit_by | nvarchar(50) | Y |  |  |
| 21 | is_supervisor_submit_date | datetime | Y |  |  |
| 22 | is_tester_submit_remark | varchar(500) | Y |  |  |
| 23 | is_reviewer_submit_remark | varchar(500) | Y |  |  |
| 24 | is_supervisor_submit_remark | varchar(500) | Y |  |  |
| 25 | is_supervisor_submit_status | nvarchar(50) | Y |  |  |
| 26 | standard_result | nvarchar(50) | Y |  |  |
| 27 | standard_result_between | nvarchar(50) | Y |  |  |
| 28 | prefix_limit | nvarchar(50) | Y |  |  |
| 29 | frequency_type | nvarchar(100) | Y |  |  |
| 30 | test_unit | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_analysis_test_fg | CLUSTERED | PK | analysis_test_fg_id |  | 628/914/592847/645 |
| <Name of Missing Index, sysname,> | NONCLUSTERED |  | qaqc_scan_fg_id |  | 592778/0/0/645 |
| _dta_index_t_lims_qaqc_analysis_test_fg_5_1747641419__K2_K8_21_24 | NONCLUSTERED |  | qaqc_scan_fg_id,create_date | is_supervisor_submit_date,is_supervisor_submit_remark | 0/22/0/645 |
| _dta_index_t_lims_qaqc_analysis_test_fg_5_1747641419__K2_K1_K25_K8_19_21_24 | NONCLUSTERED |  | qaqc_scan_fg_id,analysis_test_fg_id,is_supervisor_submit_status,create_date | is_supervisor_submit,is_supervisor_submit_date,is_supervisor_submit_remark | 148/0/0/645 |
| _dta_index_t_lims_qaqc_analysis_test_fg_5_1747641419__K25_K2_K8_1_19_21_24 | NONCLUSTERED |  | is_supervisor_submit_status,qaqc_scan_fg_id,create_date | analysis_test_fg_id,is_supervisor_submit,is_supervisor_submit_date,is_supervisor_submit_remark | 0/13/0/645 |

<a id="t_lims_qaqc_analysis_transaction"></a>
#### t_lims_qaqc_analysis_transaction

Rows: **265,271** · Size: 67,144 KB · Created: 2022-03-14 15:29:59 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | log_type | nvarchar(25) | Y |  |  |
| 3 | qaqc_scan_id | uniqueidentifier | N |  |  |
| 4 | manage_method_item_id | uniqueidentifier | N |  |  |
| 5 | result | nvarchar(50) | N |  |  |
| 6 | result_between | nvarchar(50) | Y |  |  |
| 7 | supplier_id | uniqueidentifier | Y |  | The supplier code used for identifying the supplier/vendor.  It is the human understandable code associated with the owner. |
| 8 | receive_date | datetime | Y |  |  |
| 9 | uom_id | uniqueidentifier | Y |  |  |
| 10 | transation_by | nvarchar(50) | Y |  |  |
| 11 | transaction_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_transaction | CLUSTERED | PK | tran_id |  | 333/5/0/338 |

<a id="t_lims_qaqc_analysis_transaction_bulk"></a>
#### t_lims_qaqc_analysis_transaction_bulk

Rows: **220,587** · Size: 51,528 KB · Created: 2022-11-17 12:17:33 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | log_type | nvarchar(25) | Y |  |  |
| 3 | qaqc_scan_bulk_id | uniqueidentifier | N |  |  |
| 4 | manage_method_item_id | uniqueidentifier | N |  |  |
| 5 | result | nvarchar(50) | N |  |  |
| 6 | result_between | nvarchar(50) | Y |  |  |
| 7 | supplier_id | uniqueidentifier | Y |  |  |
| 8 | receive_date | datetime | Y |  |  |
| 9 | uom_id | uniqueidentifier | Y |  |  |
| 10 | transation_by | nvarchar(50) | Y |  |  |
| 11 | transaction_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_analysis_transaction_bulk | CLUSTERED | PK | tran_id |  | 255/3/0/258 |

<a id="t_lims_qaqc_analysis_transaction_fg"></a>
#### t_lims_qaqc_analysis_transaction_fg

Rows: **88,308** · Size: 20,744 KB · Created: 2022-12-13 13:04:22 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | log_type | nvarchar(25) | Y |  |  |
| 3 | qaqc_scan_fg_id | uniqueidentifier | N |  |  |
| 4 | manage_method_item_id | uniqueidentifier | N |  |  |
| 5 | result | nvarchar(50) | N |  |  |
| 6 | result_between | nvarchar(50) | Y |  |  |
| 7 | supplier_id | uniqueidentifier | Y |  |  |
| 8 | receive_date | datetime | Y |  |  |
| 9 | uom_id | uniqueidentifier | Y |  |  |
| 10 | transation_by | nvarchar(50) | Y |  |  |
| 11 | transaction_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_analysis_transaction_fg | CLUSTERED | PK | tran_id |  | 569/3/0/572 |

<a id="t_lims_qaqc_coa_parameter_test"></a>
#### t_lims_qaqc_coa_parameter_test

Rows: **0** · Size: 72 KB · Created: 2026-07-14 10:27:58 · Modified: 2026-07-15 15:17:04

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | coa_parameter_test_id | uniqueidentifier | N | PK |  |
| 2 | receipt_detail_id | uniqueidentifier | N | FK→t_lims_inbound_receive.receipt_detail_id |  |
| 3 | manage_coa_parameter_id | uniqueidentifier | N | FK→t_lims_manage_coa_parameter.manage_coa_parameter_id | DEFAULT (newid()) |
| 4 | result | nvarchar(50) | N |  |  |
| 5 | result_between | nvarchar(50) | Y |  |  |
| 6 | remark | nvarchar(500) | Y |  |  |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | standard_result | nvarchar(50) | Y |  |  |
| 12 | standard_result_between | nvarchar(50) | Y |  |  |
| 13 | prefix_limit | nvarchar(50) | Y |  |  |
| 14 | frequency_type | nvarchar(100) | Y |  |  |
| 15 | test_unit | nvarchar(50) | Y |  |  |
| 16 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 17 | submit | bit | Y |  |  |
| 18 | submit_status | nvarchar(25) | Y |  |  |
| 19 | submit_by | nvarchar(50) | Y |  |  |
| 20 | submit_date | datetime | Y |  |  |
| 21 | submit_remark | varchar(500) | Y |  |  |
| 22 | approve | bit | Y |  |  |
| 23 | approve_status | nvarchar(25) | Y |  |  |
| 24 | approve_by | nvarchar(50) | Y |  |  |
| 25 | approve_date | datetime | Y |  |  |
| 26 | approve_remark | varchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_coa_parameter_test | CLUSTERED | PK | coa_parameter_test_id |  | 165/250/0/36 |

<a id="t_lims_qaqc_coa_parameter_transaction"></a>
#### t_lims_qaqc_coa_parameter_transaction

Rows: **6** · Size: 72 KB · Created: 2026-07-14 10:29:46 · Modified: 2026-07-14 10:29:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | log_type | nvarchar(25) | Y |  |  |
| 3 | receipt_detail_id | uniqueidentifier | N |  |  |
| 4 | manage_coa_parameter_id | uniqueidentifier | N |  |  |
| 5 | result | nvarchar(50) | N |  |  |
| 6 | result_between | nvarchar(50) | Y |  |  |
| 7 | receive_date | datetime | Y |  |  |
| 8 | uom_id | uniqueidentifier | Y |  |  |
| 9 | transation_by | nvarchar(50) | Y |  |  |
| 10 | transaction_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_coa_parameter_log | CLUSTERED | PK | tran_id |  | 6/13/0/17 |

<a id="t_lims_qaqc_process_control_bulk_test"></a>
#### t_lims_qaqc_process_control_bulk_test

Rows: **170,513** · Size: 89,952 KB · Created: 2022-11-07 14:14:56 · Modified: 2025-09-17 13:45:22

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | process_control_test_id | uniqueidentifier | N | PK |  |
| 2 | receipt_detail_id | uniqueidentifier | N | FK→t_lims_inbound_receive_bulk.receipt_detail_id |  |
| 3 | manage_process_control_id | uniqueidentifier | N | FK→t_lims_manage_process_control.manage_process_control_id | DEFAULT (newid()) |
| 4 | result | nvarchar(50) | N |  |  |
| 5 | result_between | nvarchar(50) | Y |  |  |
| 6 | remark | nvarchar(500) | Y |  |  |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | standard_result | nvarchar(50) | Y |  |  |
| 12 | standard_result_between | nvarchar(50) | Y |  |  |
| 13 | prefix_limit | nvarchar(50) | Y |  |  |
| 14 | frequency_type | nvarchar(100) | Y |  |  |
| 15 | test_unit | nvarchar(50) | Y |  |  |
| 16 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 17 | submit | bit | Y |  |  |
| 18 | submit_status | nvarchar(25) | Y |  |  |
| 19 | submit_by | nvarchar(50) | Y |  |  |
| 20 | submit_date | datetime | Y |  |  |
| 21 | submit_remark | varchar(500) | Y |  |  |
| 22 | approve | bit | Y |  |  |
| 23 | approve_status | nvarchar(25) | Y |  |  |
| 24 | approve_by | nvarchar(50) | Y |  |  |
| 25 | approve_date | datetime | Y |  |  |
| 26 | approve_remark | varchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_process_control_test | CLUSTERED | PK | process_control_test_id |  | 1740/37/176/26 |
| idx_qaqc_process_control_bulk_test_receipt_detail_id | NONCLUSTERED |  | receipt_detail_id |  | 30/0/0/12 |
| idx_qaqc_process_control_bulk_test_manage_process_control_id | NONCLUSTERED |  | manage_process_control_id |  | 0/0/0/12 |
| _dta_index_t_lims_qaqc_process_control_bulk_5_1098591102__K2_20_25 | NONCLUSTERED |  | receipt_detail_id | submit_date,approve_date | 169/0/0/14 |

<a id="t_lims_qaqc_process_control_bulk_transaction"></a>
#### t_lims_qaqc_process_control_bulk_transaction

Rows: **459,258** · Size: 106,056 KB · Created: 2022-11-01 13:39:26 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | log_type | nvarchar(25) | Y |  |  |
| 3 | receipt_detail_id | uniqueidentifier | N |  |  |
| 4 | manage_process_control_id | uniqueidentifier | N |  |  |
| 5 | result | nvarchar(50) | N |  |  |
| 6 | result_between | nvarchar(50) | Y |  |  |
| 7 | receive_date | datetime | Y |  |  |
| 8 | uom_id | uniqueidentifier | Y |  |  |
| 9 | transation_by | nvarchar(50) | Y |  |  |
| 10 | transaction_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_process_control_log | CLUSTERED | PK | tran_id |  | 28/11/0/39 |

<a id="t_lims_qaqc_process_control_fg_test"></a>
#### t_lims_qaqc_process_control_fg_test

Rows: **118,329** · Size: 61,208 KB · Created: 2022-11-07 14:14:56 · Modified: 2025-09-02 11:07:02

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | process_control_test_id | uniqueidentifier | N | PK |  |
| 2 | receipt_detail_id | uniqueidentifier | N | FK→t_lims_inbound_receive_fg.receipt_detail_id |  |
| 3 | manage_process_control_id | uniqueidentifier | N | FK→t_lims_manage_process_control.manage_process_control_id | DEFAULT (newid()) |
| 4 | result | nvarchar(50) | N |  |  |
| 5 | result_between | nvarchar(50) | Y |  |  |
| 6 | remark | nvarchar(500) | Y |  |  |
| 7 | create_by | nvarchar(25) | N |  |  |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | standard_result | nvarchar(50) | Y |  |  |
| 12 | standard_result_between | nvarchar(50) | Y |  |  |
| 13 | prefix_limit | nvarchar(50) | Y |  |  |
| 14 | frequency_type | nvarchar(100) | Y |  |  |
| 15 | test_unit | nvarchar(50) | Y |  |  |
| 16 | rowversion | timestamp | Y |  |  |
| 17 | submit | bit | Y |  |  |
| 18 | submit_status | nvarchar(25) | Y |  |  |
| 19 | submit_by | nvarchar(50) | Y |  |  |
| 20 | submit_date | datetime | Y |  |  |
| 21 | submit_remark | varchar(500) | Y |  |  |
| 22 | approve | bit | Y |  |  |
| 23 | approve_status | nvarchar(25) | Y |  |  |
| 24 | approve_by | nvarchar(50) | Y |  |  |
| 25 | approve_date | datetime | Y |  |  |
| 26 | approve_remark | varchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_process_control_fg_test | CLUSTERED | PK | process_control_test_id |  | 131/19/46/41 |
| _dta_index_t_lims_qaqc_process_control_fg_t_5_1194591444__K2_K8_25_26 | NONCLUSTERED |  | receipt_detail_id,create_date | approve_date,approve_remark | 11/22/0/41 |
| _dta_index_t_lims_qaqc_process_control_fg_t_5_1194591444__K2_K23_K8_22_25_26 | NONCLUSTERED |  | receipt_detail_id,approve_status,create_date | approve,approve_date,approve_remark | 72/7/0/41 |

<a id="t_lims_qaqc_process_control_fg_transaction"></a>
#### t_lims_qaqc_process_control_fg_transaction

Rows: **118,807** · Size: 30,728 KB · Created: 2022-11-01 13:51:15 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | log_type | nvarchar(25) | Y |  |  |
| 3 | receipt_detail_id | uniqueidentifier | N |  |  |
| 4 | manage_process_control_id | uniqueidentifier | N |  |  |
| 5 | result | nvarchar(50) | N |  |  |
| 6 | result_between | nvarchar(50) | Y |  |  |
| 7 | receive_date | datetime | Y |  |  |
| 8 | uom_id | uniqueidentifier | Y |  |  |
| 9 | transation_by | nvarchar(50) | Y |  |  |
| 10 | transaction_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_process_control_fg_log | CLUSTERED | PK | tran_id |  | 0/11/0/11 |

<a id="t_lims_qaqc_scan"></a>
#### t_lims_qaqc_scan

Rows: **34,070** · Size: 21,008 KB · Created: 2022-02-01 16:08:36 · Modified: 2026-09-01 15:04:08

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | qaqc_scan_id | uniqueidentifier | N | PK |  |
| 2 | receipt_detail_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_rm_code | nvarchar(50) | Y |  |  |
| 5 | item_rm_name | nvarchar(500) | Y |  |  |
| 6 | lot_number | nvarchar(50) | Y |  |  |
| 7 | expiry_date | nvarchar(8) | Y |  |  |
| 8 | mfg_date | date | Y |  |  |
| 9 | lims_scaned | nvarchar(100) | Y |  |  |
| 10 | qc_center_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 11 | qc_center_scan_by | nvarchar(50) | Y |  |  |
| 12 | qc_center_scan_date | datetime | Y |  |  |
| 13 | qc_coa_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 14 | qc_coa_by | nvarchar(50) | Y |  |  |
| 15 | qc_coa_date | datetime | Y |  |  |
| 16 | qc_coa_remark | nvarchar(500) | Y |  |  |
| 17 | qa_coa_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 18 | qa_coa_by | nvarchar(50) | Y |  |  |
| 19 | qa_coa_date | datetime | Y |  |  |
| 20 | qa_coa_remark | nvarchar(500) | Y |  |  |
| 25 | qc_supervisor_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 26 | qc_supervisor_by | nvarchar(50) | Y |  |  |
| 27 | qc_supervisor_date | datetime | Y |  |  |
| 28 | qc_supervisor_remark | nvarchar(500) | Y |  |  |
| 29 | qa_supervisor_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 30 | qa_supervisor_by | nvarchar(50) | Y |  |  |
| 31 | qa_supervisor_date | datetime | Y |  |  |
| 32 | qa_supervisor_remark | nvarchar(500) | Y |  |  |
| 33 | microbio_plate_no | int | Y |  |  |
| 34 | is_hold | bit | Y |  | DEFAULT ((0)) |
| 35 | is_unhold | bit | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_scan | CLUSTERED | PK | qaqc_scan_id |  | 582/1960/715/279 |
| idx_lims_qaqc_scan | NONCLUSTERED |  | receipt_detail_id,qaqc_scan_id |  | 837/6/0/221 |

Referenced by: `t_lims_lab_chemical_brix`(qaqc_scan_id), `t_lims_lab_chemical_dry_basis`(qaqc_scan_id), `t_lims_lab_chemical_fat`(qaqc_scan_id), `t_lims_lab_chemical_islb`(qaqc_scan_id), `t_lims_lab_chemical_kf`(qaqc_scan_id), `t_lims_lab_chemical_lod`(qaqc_scan_id), `t_lims_lab_chemical_moisture`(qaqc_scan_id), `t_lims_lab_chemical_msg`(qaqc_scan_id), `t_lims_lab_chemical_nacl`(qaqc_scan_id), `t_lims_lab_chemical_ntg`(qaqc_scan_id), `t_lims_lab_chemical_ph`(qaqc_scan_id), `t_lims_lab_chemical_pt_ingredients`(qaqc_scan_id), `t_lims_lab_chemical_pt`(qaqc_scan_id), `t_lims_lab_chemical_sd`(qaqc_scan_id), `t_lims_lab_chemical_tsugar`(qaqc_scan_id), `t_lims_lab_microbio_bacillus`(qaqc_scan_id), `t_lims_lab_microbio_c_perfringens_cfu`(qaqc_scan_id), `t_lims_lab_microbio_c_perfringens_nd`(qaqc_scan_id), `t_lims_lab_microbio_coliform_cfu`(qaqc_scan_id), `t_lims_lab_microbio_coliform_mpn`(qaqc_scan_id), `t_lims_lab_microbio_coliform_nd`(qaqc_scan_id), `t_lims_lab_microbio_ecoli_cfu`(qaqc_scan_id), `t_lims_lab_microbio_ecoli_mpn`(qaqc_scan_id), `t_lims_lab_microbio_ecoli_nd`(qaqc_scan_id), `t_lims_lab_microbio_mold`(qaqc_scan_id), `t_lims_lab_microbio_s_aureus_cfu`(qaqc_scan_id), `t_lims_lab_microbio_s_aureus_nd`(qaqc_scan_id), `t_lims_lab_microbio_salmonella`(qaqc_scan_id), `t_lims_lab_microbio_tpc_swab`(qaqc_scan_id), `t_lims_lab_microbio_tpc`(qaqc_scan_id), `t_lims_lab_microbio_yeast_mold`(qaqc_scan_id), `t_lims_lab_microbio_yeast`(qaqc_scan_id), `t_lims_lab_packing_inspection`(qaqc_scan_id), `t_lims_lab_sensory_appearance`(qaqc_scan_id), `t_lims_lab_sensory_color_a`(qaqc_scan_id), `t_lims_lab_sensory_color_b`(qaqc_scan_id), `t_lims_lab_sensory_color_l`(qaqc_scan_id), `t_lims_lab_sensory_color`(qaqc_scan_id), `t_lims_lab_sensory_flavor`(qaqc_scan_id), `t_lims_lab_sensory_odour`(qaqc_scan_id), `t_lims_lab_sensory`(qaqc_scan_id), `t_lims_qaqc_analysis_test`(qaqc_scan_id)

<a id="t_lims_qaqc_scan_bulk"></a>
#### t_lims_qaqc_scan_bulk

Rows: **13,279** · Size: 5,064 KB · Created: 2022-11-17 11:45:48 · Modified: 2026-09-01 15:04:08

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | qaqc_scan_bulk_id | uniqueidentifier | N | PK |  |
| 2 | receipt_detail_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_rm_code | nvarchar(50) | Y |  |  |
| 5 | item_rm_name | nvarchar(500) | Y |  |  |
| 6 | lot_number | nvarchar(50) | Y |  |  |
| 7 | expiry_date | nvarchar(8) | Y |  |  |
| 8 | mfg_date | date | Y |  |  |
| 9 | lims_scaned | nvarchar(100) | Y |  |  |
| 10 | qc_center_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 11 | qc_center_scan_by | nvarchar(50) | Y |  |  |
| 12 | qc_center_scan_date | datetime | Y |  |  |
| 13 | microbio_plate_no | int | Y |  |  |
| 14 | is_hold | bit | Y |  | DEFAULT ((0)) |
| 15 | is_unhold | bit | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_scan_bulk | CLUSTERED | PK | qaqc_scan_bulk_id |  | 396/1348/0/179 |

Referenced by: `t_lims_bulk_lab_chemical_brix`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_dry_basis`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_fat`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_islb`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_kf`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_lod`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_moisture`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_msg`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_nacl`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_ntg`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_ph`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_pt_ingredients`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_pt`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_sd`(qaqc_scan_bulk_id), `t_lims_bulk_lab_chemical_tsugar`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_bacillus`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_c_perfringens_cfu`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_c_perfringens_nd`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_coliform_cfu`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_coliform_mpn`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_coliform_nd`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_ecoli_cfu`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_ecoli_mpn`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_ecoli_nd`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_mold`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_s_aureus_cfu`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_s_aureus_nd`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_salmonella`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_tpc_swab`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_tpc`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_yeast_mold`(qaqc_scan_bulk_id), `t_lims_bulk_lab_microbio_yeast`(qaqc_scan_bulk_id), `t_lims_bulk_lab_sensory_appearance`(qaqc_scan_bulk_id), `t_lims_bulk_lab_sensory_color_a`(qaqc_scan_bulk_id), `t_lims_bulk_lab_sensory_color_b`(qaqc_scan_bulk_id), `t_lims_bulk_lab_sensory_color_l`(qaqc_scan_bulk_id), `t_lims_bulk_lab_sensory_color`(qaqc_scan_bulk_id), `t_lims_bulk_lab_sensory_flavor`(qaqc_scan_bulk_id), `t_lims_bulk_lab_sensory_odour`(qaqc_scan_bulk_id), `t_lims_bulk_lab_sensory`(qaqc_scan_bulk_id), `t_lims_qaqc_analysis_test_bulk`(qaqc_scan_bulk_id)

<a id="t_lims_qaqc_scan_fg"></a>
#### t_lims_qaqc_scan_fg

Rows: **51,003** · Size: 28,304 KB · Created: 2022-12-09 14:05:29 · Modified: 2026-09-01 15:04:08

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | qaqc_scan_fg_id | uniqueidentifier | N | PK |  |
| 2 | receipt_detail_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_rm_code | nvarchar(50) | Y |  |  |
| 5 | item_rm_name | nvarchar(500) | Y |  |  |
| 6 | lot_number | nvarchar(50) | Y |  |  |
| 7 | expiry_date | nvarchar(8) | Y |  |  |
| 8 | mfg_date | date | Y |  |  |
| 9 | lims_scaned | nvarchar(100) | Y |  |  |
| 10 | qc_center_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 11 | qc_center_scan_by | nvarchar(50) | Y |  |  |
| 12 | qc_center_scan_date | datetime | Y |  |  |
| 13 | microbio_plate_no | int | Y |  |  |
| 14 | is_hold | bit | Y |  | DEFAULT ((0)) |
| 15 | is_unhold | bit | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_qaqc_scan_fg | CLUSTERED | PK | qaqc_scan_fg_id |  | 707/4/401/189 |
| _dta_index_t_lims_qaqc_scan_fg_5_1667641134__K1_K2_4_9_10_11_12_14_15 | NONCLUSTERED |  | qaqc_scan_fg_id,receipt_detail_id | item_rm_code,lims_scaned,qc_center_status,qc_center_scan_by,qc_center_scan_date,is_hold,is_unhold | 3/1585/0/189 |

Referenced by: `t_lims_fg_lab_chemical_brix`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_dry_basis`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_fat`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_islb`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_kf`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_lod`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_moisture`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_msg`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_nacl`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_ntg`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_ph`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_pt_ingredients`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_pt`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_sd`(qaqc_scan_fg_id), `t_lims_fg_lab_chemical_tsugar`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_bacillus`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_c_perfringens_cfu`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_c_perfringens_nd`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_coliform_cfu`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_coliform_mpn`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_coliform_nd`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_ecoli_cfu`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_ecoli_mpn`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_ecoli_nd`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_mold`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_s_aureus_cfu`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_s_aureus_nd`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_salmonella`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_tpc_swab`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_tpc`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_yeast_mold`(qaqc_scan_fg_id), `t_lims_fg_lab_microbio_yeast`(qaqc_scan_fg_id), `t_lims_fg_lab_sensory_appearance`(qaqc_scan_fg_id), `t_lims_fg_lab_sensory_color_a`(qaqc_scan_fg_id), `t_lims_fg_lab_sensory_color_b`(qaqc_scan_fg_id), `t_lims_fg_lab_sensory_color_l`(qaqc_scan_fg_id), `t_lims_fg_lab_sensory_color`(qaqc_scan_fg_id), `t_lims_fg_lab_sensory_cook_do`(qaqc_scan_fg_id), `t_lims_fg_lab_sensory_flavor`(qaqc_scan_fg_id), `t_lims_fg_lab_sensory_odour`(qaqc_scan_fg_id), `t_lims_fg_lab_sensory`(qaqc_scan_fg_id), `t_lims_qaqc_analysis_test_fg`(qaqc_scan_fg_id)

<a id="t_lims_transaction"></a>
#### t_lims_transaction

Rows: **1,475,620** · Size: 1,131,984 KB · Created: 2021-12-21 06:41:46 · Modified: 2024-11-08 13:02:09

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_master_id | uniqueidentifier | Y | FK→t_wms_wh.wh_master_id | Warehouse ID |
| 3 | transaction_type | nvarchar(50) | Y |  |  |
| 4 | log_type | nvarchar(50) | Y |  |  |
| 5 | wh_item_master_id | uniqueidentifier | Y | FK→t_wms_wh_item.wh_item_master_id |  |
| 6 | supplier_id | uniqueidentifier | Y | FK→t_wms_supplier.supplier_id | The supplier code used for identifying the supplier/vendor.  It is the human understandable code associated with the owner. |
| 7 | manufacturer_id | uniqueidentifier | Y | FK→t_lims_manufacturer.manufacturer_id | The supplier code used for identifying the supplier/vendor.  It is the human understandable code associated with the owner. |
| 8 | receive_date | datetime | Y |  |  |
| 9 | lot_number | nvarchar(50) | Y |  |  |
| 10 | expiry_date | nvarchar(8) | Y |  |  |
| 11 | mfg_date | date | Y |  |  |
| 12 | quantity | float | Y |  |  |
| 13 | uom_id | uniqueidentifier | Y | FK→t_lims_uom.uom_id |  |
| 14 | status | nvarchar(50) | Y |  | DEFAULT ('OPEN') |
| 15 | status_submit | nvarchar(50) | Y |  |  |
| 16 | submit_by | nvarchar(50) | Y |  |  |
| 17 | submit_date | datetime | Y |  |  |
| 18 | transation_by | nvarchar(50) | Y |  |  |
| 19 | transaction_date | datetime | Y |  |  |
| 20 | remark_qaqc | nvarchar(100) | Y |  |  |
| 21 | rowversion | timestamp | N |  |  |
| 22 | is_interface | varchar(3) | Y |  | DEFAULT ('NO') |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_lims_transaction | CLUSTERED | PK | tran_id |  | 596/2/1/598 |
| _dta_index_t_lims_transaction_5_219967960__K3_K6_1_2_4_5_7_8_9_10_11_12_13_15_22 | NONCLUSTERED |  | transaction_type,supplier_id | tran_id,wh_master_id,log_type,wh_item_master_id,manufacturer_id,receive_date,lot_number,expiry_date,mfg_date,quantity,uom_id,status_submit,is_interface | 1/2/0/598 |

### Module: Master data (WMS heritage)

<a id="t_wms_category"></a>
#### t_wms_category

Rows: **6** · Size: 288 KB · Created: 2019-11-27 17:58:32 · Modified: 2024-12-03 15:12:36 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | category_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_category | nvarchar(50) | N |  |  |
| 3 | description | nvarchar(200) | Y |  |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_wms_category | NONCLUSTERED | PK | category_id |  | 128/0/0/0 |
| idx_category_category_id | NONCLUSTERED |  | category_id |  | 0/0/0/0 |
| idx_wms_category | NONCLUSTERED |  | category_id |  | 30/147/0/0 |

Referenced by: `t_lims_uom`(category_id), `t_sw_item`(category_id), `t_wms_item_category`(category_id), `t_wms_item`(category_id), `t_wms_sub_category`(category_id)

<a id="t_wms_email"></a>
#### t_wms_email

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:55:08 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | type | nvarchar(40) | N | PK |  |
| 2 | subject | nvarchar(200) | Y |  |  |
| 3 | detail | nvarchar(500) | Y |  |  |
| 4 | email_to | nvarchar(200) | Y |  |  |
| 5 | email_cc | nvarchar(200) | Y |  |  |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 7 | create_by | nvarchar(25) | N |  | DEFAULT ('SYSTEM') |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_email | CLUSTERED | PK | type |  | 0/0/0/0 |

<a id="t_wms_item"></a>
#### t_wms_item

Rows: **884** · Size: 1,984 KB · Created: 2019-11-27 18:04:51 · Modified: 2025-11-27 09:11:47 · **HEAP**

Description: The table is used to hold all of the item master information for the items defined in the warehouse.

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_master_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | owner_id | uniqueidentifier | N | FK→t_wms_owner.owner_id |  |
| 3 | category_id | uniqueidentifier | N | FK→t_wms_category.category_id | Item Category used for categorizing items. |
| 4 | item_number | nvarchar(50) | N |  |  |
| 5 | description | nvarchar(200) | Y |  |  |
| 6 | lot_control | varchar(5) | N |  | DEFAULT (N'NONE'); Indicates how lot numbers for individual items will be handled. Valid values are: NONE – None. FULL – Full (lot number is tracked within the four walls of the warehouse). TRACE – Trace (lot number is captured during inbound and outbound processes and stored in the transaction log only). INTRACE – Inbound Trace (lot number is captured during inbound processes and stored in the transaction log only). OUTTRACE – Outbound Trace (lot number is captured at the point of picking to fulfill an order and tracked during outbound processes and stored in the transaction log only). |
| 7 | sn_control | varchar(5) | N |  | DEFAULT (N'NONE'); Indicates how lot numbers for individual items will be handled. Valid values are: NONE – None. FULL – Full (serial number is tracked within the four walls of the warehouse). TRACE – Trace (serial number is captured during inbound and outbound processes and stored in the transaction log only). INTRACE – Inbound Trace (serial number is captured during inbound processes and stored in the transaction log only). OUTTRACE – Outbound Trace (serial number is captured at the point of picking to fulfill an order and tracked during outbound processes and stored in the transaction log only). |
| 8 | expiry_date_control | varchar(5) | N |  | DEFAULT (N'NONE'); Indicates how lot numbers for individual items will be handled. Valid values are: NONE – None. FULL – Full (expiry date is tracked within the four walls of the warehouse). TRACE – Trace (expiry date is captured during inbound and outbound processes and stored in the transaction log only). INTRACE – Inbound Trace (expiry date is captured during inbound processes and stored in the transaction log only). OUTTRACE – Outbound Trace (expiry date is captured at the point of picking to fulfill an order and tracked during outbound processes and stored in the transaction log only). |
| 9 | attribute1_control | varchar(5) | N |  | DEFAULT (N'NONE') |
| 10 | attribute2_control | varchar(5) | N |  | DEFAULT (N'NONE') |
| 11 | attribute3_control | varchar(5) | N |  | DEFAULT (N'NONE') |
| 12 | attribute4_control | varchar(5) | N |  | DEFAULT (N'NONE') |
| 13 | attribute5_control | varchar(5) | N |  | DEFAULT (N'NONE') |
| 14 | days_to_expire | int | Y |  | The number of days to expire, used in conjunction with the expiry date. |
| 15 | fifo_window | int | Y |  | The number of days to allow as a fifo window, used in conjunction with the receipt date. |
| 16 | wh_reorder_point | float | Y |  | The reorder point for items in the warehouse this field is only used for printing reports for VMI purposes. |
| 17 | wh_reorder_qty | float | Y |  | The reorder quantity for items in the warehouse this field is only used for printing reports for VMI purposes. |
| 18 | min_qty | float | Y |  |  |
| 19 | max_qty | float | Y |  |  |
| 20 | cost | float | Y |  | The average cost of the item, this field is only used for printing reports. |
| 21 | price | float | Y |  | The price of the item, this field is only used for printing reports. |
| 22 | dg_code | nvarchar(50) | Y |  |  |
| 23 | inventory_type | nvarchar(40) | Y |  |  |
| 24 | is_kit | nvarchar(3) | N |  | DEFAULT (N'NO'); Valid values are : YES, NO |
| 25 | is_bom | nvarchar(3) | Y |  | DEFAULT (N'NO'); Valid values are : YES, NO |
| 26 | model | nvarchar(100) | Y |  | The model column to identify the model of the item. |
| 27 | style | nvarchar(100) | Y |  | The style column to identify the style of the item. |
| 28 | color | nvarchar(100) | Y |  | The color column to identify the color of the item. |
| 29 | size | nvarchar(100) | Y |  | The size column to identify the size of the item. |
| 30 | coo | nvarchar(100) | Y |  | The country of origin used to display and reporting. |
| 31 | grade | nvarchar(40) | Y |  |  |
| 32 | user_def1 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 33 | user_def2 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 34 | user_def3 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 35 | user_def4 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 36 | user_def5 | nvarchar(50) | Y |  | User Defined Field for holding numeric information. |
| 37 | user_def6 | nvarchar(50) | Y |  | User Defined Field for holding numeric information. |
| 38 | user_def7 | float | Y |  | User Defined Field for holding datetime information. |
| 39 | user_def8 | float | Y |  |  |
| 40 | user_def9 | datetime | Y |  |  |
| 41 | user_def10 | datetime | Y |  | User Defined Field for holding datetime information. |
| 42 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 43 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 44 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 45 | update_by | nvarchar(25) | Y |  |  |
| 46 | update_date | datetime | Y |  |  |
| 47 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 48 | sub_category_id | varchar(40) | Y |  |  |
| 49 | raw_material_name | nvarchar(200) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| IX_t_wms_item | NONCLUSTERED | UQ | owner_id,item_number |  | 0/0/0/1 |
| pk_t_wms_item | NONCLUSTERED | PK | item_master_id |  | 979/0/0/1 |
| idx_wms_item_item_master_id | NONCLUSTERED |  | item_master_id |  | 0/0/0/1 |
| idx_item_item_master_id | NONCLUSTERED |  | item_master_id |  | 0/0/0/1 |
| idx_item_category_id | NONCLUSTERED |  | category_id |  | 0/0/0/1 |
| idx_wms_item | NONCLUSTERED |  | item_master_id |  | 245/30/0/1 |
| _dta_index_t_wms_item_5_324196205__K3_K1 | NONCLUSTERED |  | category_id,item_master_id |  | 4061/83/0/1 |

Referenced by: `t_lims_halal`(item_master_id), `t_lims_inbound_receive_bulk`(item_master_id), `t_lims_inbound_receive_fg`(item_master_id), `t_lims_inbound_receive`(item_master_id), `t_wms_item_bom`(item_master_id), `t_wms_item_bulk_rm`(item_master_id), `t_wms_item_bulk`(item_master_id), `t_wms_item_crossref`(item_master_id), `t_wms_item_fg_rm`(item_master_id), `t_wms_item_fg`(item_master_id), `t_wms_item_pm`(item_master_id), `t_wms_item_qa`(item_master_id), `t_wms_item_rm`(item_master_id), `t_wms_item_uom`(item_master_id), `t_wms_wh_item`(item_master_id)

<a id="t_wms_item_bom"></a>
#### t_wms_item_bom

Rows: **0** · Size: 0 KB · Created: 2021-05-11 14:04:31 · Modified: 2024-12-03 15:12:30

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | bom_id | int | N | PK | IDENTITY |
| 2 | wh_master_id | uniqueidentifier | N | FK→t_wms_wh.wh_master_id | Foreign Key Link to the Warehouse Table. |
| 3 | wh_id | nvarchar(25) | N |  | Warehouse ID |
| 4 | owner_id | uniqueidentifier | N | FK→t_wms_owner.owner_id |  |
| 5 | owner_code | nvarchar(40) | N |  |  |
| 6 | wh_item_master_id | uniqueidentifier | N | FK→t_wms_wh_item.wh_item_master_id | DEFAULT (newid()); Identifier. (GUID) |
| 7 | item_master_id | uniqueidentifier | N | FK→t_wms_item.item_master_id |  |
| 8 | item_number | nvarchar(50) | N |  |  |
| 9 | item_uom_id | uniqueidentifier | N | FK→t_wms_item_uom.item_uom_id | DEFAULT (newid()); Primary Key Identifier. (GUID) |
| 10 | uom | nvarchar(20) | N |  | Unit of measure. Some suggested values are: CS – Case EA – Each IN – Inches KG – Kilograms LT – Liters PL – Pallet These values are usually a maximum of 3 characters.  |
| 11 | is_bom_item | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 12 | bom_desc | varchar(255) | Y |  |  |
| 13 | bom_raw_code | nvarchar(50) | Y |  |  |
| 14 | bom_raw_uom | nvarchar(10) | Y |  |  |
| 15 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 16 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 17 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 18 | update_by | nvarchar(25) | Y |  |  |
| 19 | update_date | datetime | Y |  |  |
| 20 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_item_bom_owner | CLUSTERED | PK | bom_id |  | 0/1/0/0 |

<a id="t_wms_item_bom_detail"></a>
#### t_wms_item_bom_detail

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:39:49 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | bom_detail_id | int | N | PK | IDENTITY |
| 2 | bom_id | int | N |  |  |
| 3 | line_no | varchar(10) | N |  |  |
| 4 | description | nvarchar(255) | Y |  |  |
| 5 | quantity | float | Y |  |  |
| 6 | wh_item_master_id | uniqueidentifier | N |  | DEFAULT (newid()); Identifier. (GUID) |
| 7 | item_master_id | uniqueidentifier | N |  |  |
| 8 | item_number | nvarchar(50) | N |  |  |
| 9 | item_uom_id | uniqueidentifier | N |  | DEFAULT (newid()); Primary Key Identifier. (GUID) |
| 10 | uom | nvarchar(20) | N |  | Unit of measure. Some suggested values are: CS – Case EA – Each IN – Inches KG – Kilograms LT – Liters PL – Pallet These values are usually a maximum of 3 characters.  |
| 11 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 12 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 13 | update_by | nvarchar(25) | Y |  |  |
| 14 | update_date | datetime | Y |  |  |
| 15 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_item_bom_agency_detail | CLUSTERED | PK | bom_detail_id |  | 0/1/0/0 |

<a id="t_wms_item_bulk"></a>
#### t_wms_item_bulk

Rows: **0** · Size: 0 KB · Created: 2022-09-05 13:36:07 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_master_id | uniqueidentifier | Y | FK→t_wms_item.item_master_id |  |
| 2 | item_bulk_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 3 | bulk_code | nvarchar(50) | Y |  |  |
| 4 | bulk_name | nvarchar(50) | Y |  |  |
| 5 | item_bulk_shelf_life_day | int | Y |  |  |
| 6 | item_bulk_shelf_life_unit | varchar(50) | Y |  |  |
| 7 | remark | varchar(500) | Y |  |  |
| 8 | is_sensory | bit | Y |  |  |
| 9 | sensory_name | varchar(50) | Y |  |  |
| 10 | sensory_unit | varchar(50) | Y |  |  |
| 11 | is_chemical | bit | Y |  |  |
| 12 | chemical_name | varchar(50) | Y |  |  |
| 13 | chemical_unit | varchar(50) | Y |  |  |
| 14 | is_physical | bit | Y |  |  |
| 15 | physical_name | varchar(50) | Y |  |  |
| 16 | physical_unit | varchar(50) | Y |  |  |
| 17 | is_microbio | bit | Y |  |  |
| 18 | microbio_name | varchar(50) | Y |  |  |
| 19 | microbio_unit | varchar(50) | Y |  |  |
| 20 | is_reserve | bit | Y |  |  |
| 21 | reserve_name | varchar(50) | Y |  |  |
| 22 | reserve_unit | varchar(50) | Y |  |  |
| 23 | is_active | nchar(3) | Y |  |  |
| 24 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 25 | create_by | nvarchar(25) | Y |  |  |
| 26 | update_date | datetime | Y |  |  |
| 27 | update_by | nvarchar(25) | Y |  |  |
| 28 | analysis_result | bit | Y |  |  |
| 29 | coa | bit | Y |  |  |
| 30 | is_interface | bit | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wm_item_bulk | CLUSTERED | PK | item_bulk_id |  | 0/3/0/0 |

Referenced by: `t_wms_item_bulk_rm`(item_bulk_id)

<a id="t_wms_item_bulk_fg"></a>
#### t_wms_item_bulk_fg

Rows: **142** · Size: 72 KB · Created: 2024-10-17 12:49:56 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | bulk_fg_item_id | uniqueidentifier | N | PK |  |
| 2 | bulk_item_rm_id | uniqueidentifier | Y | FK→t_wms_item_rm.item_rm_id |  |
| 3 | fg_item_rm_id | uniqueidentifier | Y | FK→t_wms_item_rm.item_rm_id |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_date | datetime | Y |  | DEFAULT (getdate()); Date and Time the record was created |
| 6 | create_by | nvarchar(25) | Y |  | User ID of the person that create the record. |
| 7 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_item_bulk_fg | CLUSTERED | PK | bulk_fg_item_id |  | 0/24/0/0 |

<a id="t_wms_item_bulk_rm"></a>
#### t_wms_item_bulk_rm

Rows: **0** · Size: 0 KB · Created: 2021-12-14 11:49:04 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_bulk_rm_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_bulk_id | uniqueidentifier | Y | FK→t_wms_item_bulk.item_bulk_id | DEFAULT (newid()) |
| 3 | item_master_id | uniqueidentifier | Y | FK→t_wms_item.item_master_id |  |
| 4 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 5 | create_by | nvarchar(25) | Y |  |  |
| 6 | update_date | datetime | Y |  |  |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | sequence | float | Y |  |  |
| 9 | weight | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_item_bulk_rm | CLUSTERED | PK | item_bulk_rm_id |  | 0/1/0/0 |

<a id="t_wms_item_category"></a>
#### t_wms_item_category

Rows: **0** · Size: 0 KB · Created: 2019-11-27 18:05:31 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_category_id | uniqueidentifier | N | PK |  |
| 2 | category_id | uniqueidentifier | N | FK→t_wms_category.category_id | DEFAULT (newid()) |
| 3 | sub_category_id | uniqueidentifier | N |  |  |
| 4 | sub_category | nvarchar(50) | N |  |  |
| 5 | description | nvarchar(200) | Y |  |  |
| 6 | create_by | nvarchar(25) | N |  |  |
| 7 | create_date | datetime | N |  |  |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_item_category | CLUSTERED | PK | item_category_id |  | 0/0/0/0 |

<a id="t_wms_item_crossref"></a>
#### t_wms_item_crossref

Rows: **0** · Size: 72 KB · Created: 2019-11-27 18:05:24 · Modified: 2024-10-29 11:27:46 · **HEAP**

Description: The table is used to hold alternate part numbers for the Item that can be used as a cross reference when the item number bar code is not available. 

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | alternate_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_master_id | uniqueidentifier | N | FK→t_wms_item.item_master_id |  |
| 3 | alternate_item_number | nvarchar(40) | N |  |  |
| 4 | item_uom_id | uniqueidentifier | Y | FK→t_wms_item_uom.item_uom_id | DEFAULT (newid()); Primary Key Identifier. (GUID) |
| 5 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 6 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| IX_t_wms_item_crossref | NONCLUSTERED | UQ | item_master_id,alternate_item_number |  | 1/0/0/0 |
| pk_t_wms_item_crossref | NONCLUSTERED | PK | alternate_id |  | 0/0/0/0 |

<a id="t_wms_item_fg"></a>
#### t_wms_item_fg

Rows: **1** · Size: 72 KB · Created: 2021-08-17 13:10:07 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_master_id | uniqueidentifier | Y | FK→t_wms_item.item_master_id |  |
| 2 | item_fg_id | uniqueidentifier | N | PK FK→t_wms_item_fg.item_fg_id | DEFAULT (newid()) |
| 3 | product_type | varchar(50) | Y |  |  |
| 4 | test_result | bit | Y |  |  |
| 5 | approve | bit | Y |  |  |
| 6 | approve_type | varchar(50) | Y |  |  |
| 7 | remark | varchar(500) | Y |  |  |
| 8 | is_sensory | bit | Y |  |  |
| 9 | sensory_name | varchar(50) | Y |  |  |
| 10 | sensory_unit | varchar(50) | Y |  |  |
| 11 | is_chemical | bit | Y |  |  |
| 12 | chemical_name | varchar(50) | Y |  |  |
| 13 | chemical_unit | varchar(50) | Y |  |  |
| 14 | is_physical | bit | Y |  |  |
| 15 | physical_name | varchar(50) | Y |  |  |
| 16 | physical_unit | varchar(50) | Y |  |  |
| 17 | is_microbio | bit | Y |  |  |
| 18 | microbio_name | varchar(50) | Y |  |  |
| 19 | microbio_unit | varchar(50) | Y |  |  |
| 20 | is_reserve | bit | Y |  |  |
| 21 | reserve_name | varchar(50) | Y |  |  |
| 22 | reserve_unit | varchar(50) | Y |  |  |
| 23 | is_active | nchar(3) | Y |  |  |
| 24 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 25 | create_by | nvarchar(25) | Y |  |  |
| 26 | update_date | datetime | Y |  |  |
| 27 | update_by | nvarchar(25) | Y |  |  |
| 28 | item_fg_shelf_life_day | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_item_fg | CLUSTERED | PK | item_fg_id |  | 0/3/0/0 |

Referenced by: `t_wms_item_fg_rm`(item_fg_id), `t_wms_item_fg`(item_fg_id)

<a id="t_wms_item_fg_rm"></a>
#### t_wms_item_fg_rm

Rows: **0** · Size: 0 KB · Created: 2021-11-15 15:01:28 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_fg_rm_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_fg_id | uniqueidentifier | Y | FK→t_wms_item_fg.item_fg_id | DEFAULT (newid()) |
| 3 | item_master_id | uniqueidentifier | Y | FK→t_wms_item.item_master_id |  |
| 5 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 6 | create_by | nvarchar(25) | Y |  |  |
| 7 | update_date | datetime | Y |  |  |
| 8 | update_by | nvarchar(25) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_item_fg_rm | CLUSTERED | PK | item_fg_rm_id |  | 0/1/0/0 |

<a id="t_wms_item_pm"></a>
#### t_wms_item_pm

Rows: **0** · Size: 0 KB · Created: 2021-09-02 15:20:08 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_master_id | uniqueidentifier | N | FK→t_wms_item.item_master_id |  |
| 2 | supplier_id | uniqueidentifier | N | FK→t_wms_supplier.supplier_id |  |
| 3 | item_pm_id | uniqueidentifier | N | PK |  |
| 4 | wrong_thickness | bit | Y |  |  |
| 5 | wrong_size_dimension | bit | Y |  |  |
| 6 | wrong_shape_appearance | bit | Y |  |  |
| 7 | heat_seal_strength | bit | Y |  |  |
| 8 | roll_damage | bit | Y |  |  |
| 9 | wrong_artwork | bit | Y |  |  |
| 10 | shade_of_color | bit | Y |  |  |
| 11 | delamination | bit | Y |  |  |
| 12 | physical_contamination | bit | Y |  |  |
| 13 | smell_contamination | bit | Y |  |  |
| 14 | easy_cut_area_position | bit | Y |  |  |
| 15 | tear_ability | bit | Y |  |  |
| 16 | over_film_joint_per_roll | bit | Y |  |  |
| 17 | bad_packaging | bit | Y |  |  |
| 18 | loop_color | bit | Y |  |  |
| 19 | leakage_tearing | bit | Y |  |  |
| 20 | leakage_of_seal | bit | Y |  |  |
| 21 | poor_artwork | bit | Y |  |  |
| 22 | un_strong_joint | bit | Y |  |  |
| 23 | wet_box | bit | Y |  |  |
| 24 | wrong_color_of_paper | bit | Y |  |  |
| 25 | more_tulcum | bit | Y |  |  |
| 26 | unsmooth_air_hole | bit | Y |  |  |
| 27 | cannot_open | bit | Y |  |  |
| 28 | wrinkle_leakage_of_box | bit | Y |  |  |
| 29 | wrong_fda_no | bit | Y |  |  |
| 30 | wet_partition | bit | Y |  |  |
| 31 | is_active | nchar(3) | Y |  |  |
| 32 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 33 | create_by | nvarchar(25) | Y |  |  |
| 34 | update_date | datetime | Y |  |  |
| 35 | update_by | nvarchar(25) | Y |  |  |
| 36 | item_pm_shelf_life_day | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_PM | CLUSTERED | PK | item_pm_id |  | 0/1/0/0 |

<a id="t_wms_item_qa"></a>
#### t_wms_item_qa

Rows: **0** · Size: 0 KB · Created: 2021-08-04 00:19:45 · Modified: 2024-12-03 15:12:29

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_master_id | uniqueidentifier | Y | FK→t_wms_item.item_master_id |  |
| 2 | supplier_id | uniqueidentifier | Y | FK→t_wms_supplier.supplier_id |  |
| 3 | item_qa_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 4 | item_qa_code | varchar(50) | Y |  |  |
| 5 | item_qa_name | varchar(500) | Y |  |  |
| 6 | pallet_pattern | varchar(50) | Y |  |  |
| 7 | is_sensory | bit | Y |  |  |
| 8 | sensory_name | varchar(50) | Y |  |  |
| 9 | sensory_unit | varchar(50) | Y |  |  |
| 10 | is_chemical | bit | Y |  |  |
| 11 | chemical_name | varchar(50) | Y |  |  |
| 12 | chemical_unit | varchar(50) | Y |  |  |
| 13 | is_physical | bit | Y |  |  |
| 14 | physical_name | varchar(50) | Y |  |  |
| 15 | physical_unit | varchar(50) | Y |  |  |
| 16 | is_microbio | bit | Y |  |  |
| 17 | microbio_name | varchar(50) | Y |  |  |
| 18 | microbio_unit | varchar(50) | Y |  |  |
| 19 | is_reserve | bit | Y |  |  |
| 20 | reserve_name | varchar(50) | Y |  |  |
| 21 | reserve_unit | varchar(50) | Y |  |  |
| 22 | is_active | nchar(3) | Y |  |  |
| 23 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 24 | create_by | nvarchar(25) | Y |  |  |
| 25 | update_date | datetime | Y |  |  |
| 26 | update_by | nvarchar(25) | Y |  |  |
| 27 | keep_location | nvarchar(100) | Y |  |  |
| 28 | is_box | bit | Y |  |  |
| 29 | quantity_box | int | Y |  |  |
| 30 | method_box | varchar(50) | Y |  |  |
| 31 | day_to_expire | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_item_qa | CLUSTERED | PK | item_qa_id |  | 0/3/0/0 |

<a id="t_wms_item_rm"></a>
#### t_wms_item_rm

Rows: **1,006** · Size: 1,520 KB · Created: 2022-01-21 15:52:18 · Modified: 2026-07-14 10:21:35

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_master_id | uniqueidentifier | Y | FK→t_wms_item.item_master_id |  |
| 2 | supplier_id | uniqueidentifier | Y | FK→t_wms_supplier.supplier_id |  |
| 3 | item_rm_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 4 | item_rm_code | varchar(50) | Y |  |  |
| 5 | item_rm_name | varchar(500) | Y |  |  |
| 6 | contaminate | bit | Y |  |  |
| 7 | analysis_result | bit | Y |  |  |
| 8 | coa | bit | Y |  |  |
| 9 | shelf_life_day | int | Y |  |  |
| 10 | shelf_life_unit | varchar(50) | Y |  |  |
| 11 | remark | varchar(500) | Y |  |  |
| 12 | is_sensory | bit | Y |  |  |
| 13 | sensory_name | varchar(50) | Y |  |  |
| 14 | sensory_unit | varchar(50) | Y |  |  |
| 15 | is_chemical | bit | Y |  |  |
| 16 | chemical_name | varchar(50) | Y |  |  |
| 17 | chemical_unit | varchar(50) | Y |  |  |
| 18 | is_physical | bit | Y |  |  |
| 19 | physical_name | varchar(50) | Y |  |  |
| 20 | physical_unit | varchar(50) | Y |  |  |
| 21 | is_microbio | bit | Y |  |  |
| 22 | microbio_name | varchar(50) | Y |  |  |
| 23 | microbio_unit | varchar(50) | Y |  |  |
| 24 | is_reserve | bit | Y |  |  |
| 25 | reserve_name | varchar(50) | Y |  |  |
| 26 | reserve_unit | varchar(50) | Y |  |  |
| 27 | is_packaging_inspection | bit | Y |  |  |
| 28 | packaging_inspection_name | varchar(50) | Y |  |  |
| 29 | packaging_inspection_unit | varchar(50) | Y |  |  |
| 30 | is_active | nchar(3) | Y |  |  |
| 31 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 32 | create_by | nvarchar(25) | Y |  |  |
| 33 | update_date | datetime | Y |  |  |
| 34 | update_by | nvarchar(25) | Y |  |  |
| 35 | contain | nvarchar(200) | Y |  |  |
| 36 | may_contain | nvarchar(200) | Y |  |  |
| 37 | allergen | bit | Y |  |  |
| 38 | low_risk | bit | Y |  |  |
| 39 | special_low_risk | bit | Y |  |  |
| 40 | special_low_risk_fqt | nvarchar(10) | Y |  |  |
| 41 | special_low_risk_qc | bit | Y |  |  |
| 42 | is_interface | bit | Y |  |  |
| 43 | process_control | bit | Y |  |  |
| 44 | alias_name | nvarchar(500) | Y |  |  |
| 45 | is_qc_receive_only | bit | Y |  |  |
| 46 | is_result_only | bit | Y |  |  |
| 48 | coa_format | nvarchar(250) | Y |  |  |
| 49 | is_fresh_food | bit | Y |  | DEFAULT ((0)) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_item_lims | CLUSTERED | PK | item_rm_id |  | 635/5963/1597/2 |
| idx_wms_item_rm_item_master_id | NONCLUSTERED |  | item_master_id |  | 279/0/0/2 |
| idx_item_rm_item_master_id | NONCLUSTERED |  | item_master_id |  | 0/20/0/2 |
| idx_item_rm_is_active | NONCLUSTERED |  | is_active |  | 100/1/0/2 |
| idx_wms_item_rm | NONCLUSTERED |  | item_master_id,supplier_id,is_active |  | 1395/104/0/2 |
| IDX_t_wms_item_rm | NONCLUSTERED |  | is_active,is_chemical,is_microbio,is_physical,is_reserve,is_sensory |  | 2/4/0/2 |

Referenced by: `t_iqc_qc_sample_data`(item_rm_id), `t_lims_coa_mapping_item`(item_rm_id), `t_lims_manage_coa_additional`(item_rm_id), `t_lims_manage_coa_parameter`(item_rm_id), `t_lims_manage_method_item`(item_rm_id), `t_lims_manage_process_control`(item_rm_id), `t_wms_item_bulk_fg`(bulk_item_rm_id), `t_wms_item_bulk_fg`(fg_item_rm_id)

<a id="t_wms_item_uom"></a>
#### t_wms_item_uom

Rows: **0** · Size: 136 KB · Created: 2020-05-12 15:39:40 · Modified: 2024-12-03 15:12:30 · **HEAP**

Description: The table is used to store information about an item’s units of measures and the conversion factor. The quantity of the item is listed in standard units. 

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_uom_id | uniqueidentifier | N | PK | DEFAULT (newid()); Primary Key Identifier. (GUID) |
| 2 | item_master_id | uniqueidentifier | N | FK→t_wms_item.item_master_id | Foreign Key link to item table. |
| 3 | uom | nvarchar(20) | N |  | Unit of measure. Some suggested values are: CS – Case EA – Each IN – Inches KG – Kilograms LT – Liters PL – Pallet These values are usually a maximum of 3 characters.  |
| 4 | primary_uom | nvarchar(3) | N |  | Yes, No (One Item must has one record : Yes) |
| 5 | conversion_factor | float | N |  | This number is multiplied by the quantity to convert from the units listed in the uom field to the UOM in the item master table. |
| 6 | sequence | int | Y |  |  |
| 7 | picking_uom | nvarchar(3) | Y |  | DEFAULT (N'YES'); Valid values are: YES, NO |
| 8 | shipping_uom | nvarchar(3) | Y |  | DEFAULT (N'YES'); Valid values are: YES, NO |
| 9 | uom_prompt | nvarchar(40) | Y |  |  |
| 10 | picking_class | nvarchar(40) | Y |  |  |
| 11 | putaway_class | nvarchar(40) | Y |  |  |
| 12 | display_ti_hi | nvarchar(3) | Y |  | DEFAULT (N'YES') |
| 13 | ti_hi_unit_per_layer | float | Y |  |  |
| 14 | ti_hi_layers_per_uom | float | Y |  |  |
| 15 | gtin | nvarchar(40) | Y |  |  |
| 16 | length | float | Y |  |  |
| 17 | width | float | Y |  |  |
| 18 | height | float | Y |  |  |
| 19 | weight | float | Y |  |  |
| 20 | gross_weight | float | Y |  |  |
| 21 | tare_weight | float | Y |  |  |
| 22 | percent_tolerance | float | Y |  |  |
| 23 | percent_tolerance_weight | float | Y |  |  |
| 24 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 25 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 26 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 27 | update_by | nvarchar(25) | Y |  |  |
| 28 | update_date | datetime | Y |  |  |
| 29 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_wms_item_uom | NONCLUSTERED | PK | item_uom_id |  | 0/0/0/0 |
| IX_t_wms_item_uom | NONCLUSTERED | UQ | item_master_id,uom |  | 1/0/0/0 |

Referenced by: `t_wms_item_bom`(item_uom_id), `t_wms_item_crossref`(item_uom_id)

<a id="t_wms_location"></a>
#### t_wms_location

Rows: **0** · Size: 0 KB · Created: 2025-01-14 11:30:21 · Modified: 2025-01-14 11:30:21 · **HEAP**

Description: The table is used to hold information about locations in the warehouse.

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | location_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_master_id | uniqueidentifier | N | FK→t_wms_wh.wh_master_id |  |
| 3 | pick_area_id | varchar(40) | Y |  |  |
| 4 | location | nvarchar(50) | N |  |  |
| 5 | description | nvarchar(200) | Y |  |  |
| 6 | loc_type | nvarchar(20) | N |  | DOOR – Door, FORK – Forklift, PD – Pickup & Delivery, PICK – Pick, PACK – Pack, QC – Quality Control/Damage, RSTG – Receipt Staging, STAGE – Staging  |
| 7 | location_status | nvarchar(20) | Y |  |  |
| 8 | length | float | Y |  | Length of the location. |
| 9 | width | float | Y |  | Width of the location. |
| 10 | height | float | Y |  | Height of the location. |
| 11 | gross_weight | float | Y |  |  |
| 12 | capacity_qty | float | Y |  |  |
| 13 | lpn_controlled | nvarchar(3) | N |  | DEFAULT ('YES') |
| 14 | mix_owners | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 15 | mix_status | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 16 | mix_items | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 17 | mix_lot | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 18 | mix_expiry_dates | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 19 | mix_attribute1 | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 20 | mix_attribute2 | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 21 | mix_attribute3 | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 22 | mix_attribute4 | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 23 | mix_attribute5 | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 24 | putaway_sequence | int | Y |  | DEFAULT ((1)) |
| 25 | pick_sequence | int | Y |  | DEFAULT ((1)) |
| 26 | override_receive_date | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 27 | x_cordinate | float | Y |  |  |
| 28 | y_cordinate | float | Y |  |  |
| 29 | location_level | nvarchar(10) | Y |  |  |
| 30 | total_volumn | float | Y |  |  |
| 31 | total_weight | float | Y |  |  |
| 32 | erp_location | nvarchar(50) | Y |  |  |
| 33 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 34 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 35 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 36 | update_by | nvarchar(25) | Y |  |  |
| 37 | update_date | datetime | Y |  |  |
| 38 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| IX_t_wms_location | NONCLUSTERED | UQ | wh_master_id,location |  | 0/0/0/0 |
| pk_t_wms_location | NONCLUSTERED | PK | location_id |  | 0/0/0/0 |

<a id="t_wms_owner"></a>
#### t_wms_owner

Rows: **1** · Size: 288 KB · Created: 2019-11-27 17:58:26 · Modified: 2024-12-03 15:12:36 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | owner_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | owner_code | nvarchar(40) | N |  |  |
| 3 | owner_number | nvarchar(40) | Y |  |  |
| 4 | owner_name | nvarchar(100) | N | FK→t_wms_owner.owner_name |  |
| 5 | description | nvarchar(200) | Y |  | Description. |
| 6 | addr_line_1 | nvarchar(300) | Y |  | Address line 1 for the supplier/vendor.  This column is not required for all operations and is used primarily for reporting purposes. |
| 7 | addr_line_2 | nvarchar(300) | Y |  | Address line 2 for the supplier/vendor.  This column is not required for all operations and is used primarily for reporting purposes. |
| 8 | addr_line_3 | nvarchar(300) | Y |  | Address line 3 for the supplier/vendor.  This column is not required for all operations and is used primarily for reporting purposes. |
| 9 | city | nvarchar(50) | Y |  | City for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 10 | province | nvarchar(50) | Y |  | Province/state for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 11 | postal_code | nvarchar(10) | Y |  | Postal code for supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 12 | country_code | nvarchar(10) | Y |  | Country Code for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 13 | country_name | nvarchar(50) | Y |  | Country name for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 14 | phone | nvarchar(50) | Y |  | Phone number for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 15 | fax | nvarchar(50) | Y |  | Fax address for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 16 | email | nvarchar(50) | Y |  | Email address for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 17 | contact | nvarchar(200) | Y |  | Contact at eth supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 18 | category | nvarchar(50) | Y |  | Category for the supplier/vendor.  Used as a means for grouping the supplier/vendor. |
| 19 | priority | nvarchar(10) | Y |  | Priority of the supplier/vendor.  Note that it is a text column and would be sorted as a character rather than a number. |
| 20 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 21 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 22 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 23 | update_by | nvarchar(25) | Y |  |  |
| 24 | update_date | datetime | Y |  |  |
| 25 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| IX_t_wms_owner_name | NONCLUSTERED | UQ | owner_name |  | 0/0/0/0 |
| IX_t_wms_owner_code | NONCLUSTERED | UQ | owner_code |  | 0/15/0/0 |
| pk_t_wms_owner | NONCLUSTERED | PK | owner_id |  | 7/0/0/0 |

Referenced by: `t_wms_item_bom`(owner_id), `t_wms_item`(owner_id), `t_wms_owner_user`(owner_id), `t_wms_owner`(owner_name), `t_wms_supplier`(owner_id)

<a id="t_wms_owner_user"></a>
#### t_wms_owner_user

Rows: **280** · Size: 200 KB · Created: 2019-11-27 18:00:05 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | owner_user_id | uniqueidentifier | N | PK |  |
| 2 | owner_id | uniqueidentifier | N | FK→t_wms_owner.owner_id |  |
| 3 | user_id | nvarchar(25) | N |  |  |
| 4 | is_active | nvarchar(3) | N |  |  |
| 5 | create_date | datetime | N |  |  |
| 6 | create_by | nvarchar(25) | N |  |  |
| 7 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_owner_user | CLUSTERED | PK | owner_user_id |  | 6/10/0/6 |

<a id="t_wms_pick_area"></a>
#### t_wms_pick_area

Rows: **0** · Size: 0 KB · Created: 2025-01-14 11:27:59 · Modified: 2025-01-14 11:28:00 · **HEAP**

Description: Stores information about pick areas defined in the warehouse.

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | pick_area_id | uniqueidentifier | N | PK |  |
| 2 | wh_master_id | uniqueidentifier | N | FK→t_wms_wh.wh_master_id |  |
| 3 | pick_area | nvarchar(50) | N |  |  |
| 4 | description | nvarchar(200) | Y |  |  |
| 5 | pick_type | nvarchar(50) | Y |  |  |
| 6 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| IX_t_wms_pick_area | NONCLUSTERED | UQ | wh_master_id,pick_area |  | 0/0/0/0 |
| pk_t_wms_pick_area | NONCLUSTERED | PK | pick_area_id |  | 0/0/0/0 |

<a id="t_wms_reason"></a>
#### t_wms_reason

Rows: **6** · Size: 216 KB · Created: 2019-11-27 18:00:09 · Modified: 2024-12-03 15:12:30 · **HEAP**

Description: Stores the reason codes and descriptions for validation purposes and interfacing to the host/ERP system

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | reason_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | reason_code | nvarchar(20) | N |  |  |
| 3 | short_description | nvarchar(25) | N |  |  |
| 4 | description | nvarchar(100) | Y |  |  |
| 5 | reason_type | nvarchar(20) | N |  |  |
| 6 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| IX_t_wms_reason | NONCLUSTERED | UQ | reason_code |  | 0/0/0/0 |
| pk_t_wms_reason | NONCLUSTERED | PK | reason_id |  | 0/0/0/0 |

<a id="t_wms_rule"></a>
#### t_wms_rule

Rows: **280** · Size: 336 KB · Created: 2019-11-27 17:59:24 · Modified: 2024-12-03 15:12:35 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | rule_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | rule_code | nvarchar(40) | N |  | PUTAWAY_RULE, PICK_RULE, WH_RULE |
| 3 | type | nvarchar(40) | N |  |  |
| 4 | name | nvarchar(100) | Y |  |  |
| 5 | condition | nvarchar(150) | Y |  |  |
| 6 | operator | nvarchar(30) | Y |  |  |
| 7 | value | nvarchar(30) | Y |  |  |
| 8 | sequence | int | Y |  | DEFAULT ((1)) |
| 9 | process_name | nvarchar(30) | Y |  |  |
| 10 | tran_type | nvarchar(20) | Y |  |  |
| 11 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are: YES : Active NO : InActive |
| 12 | create_date | datetime | N |  | DEFAULT (getdate()); Date the record was created |
| 13 | create_by | nvarchar(25) | N |  | User ID of the person that created the record |
| 14 | rowversion | timestamp | N |  | Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_wms_rule | NONCLUSTERED | PK | rule_id |  | 0/0/0/0 |

<a id="t_wms_running_bulk_receive"></a>
#### t_wms_running_bulk_receive

Rows: **15** · Size: 72 KB · Created: 2021-12-21 10:03:13 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | year | varchar(4) | N |  |  |
| 3 | month | nvarchar(2) | N |  |  |
| 4 | day | nvarchar(2) | N |  |  |
| 5 | running | int | N |  |  |
| 6 | prefix | nvarchar(5) | N |  |  |
| 7 | sufix | nvarchar(5) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_running_bulk_receive | CLUSTERED | PK | running_id |  | 0/0/0/0 |

<a id="t_wms_running_inbound_order"></a>
#### t_wms_running_inbound_order

Rows: **1,242** · Size: 200 KB · Created: 2019-11-27 18:09:52 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | year | varchar(4) | N |  |  |
| 3 | month | nvarchar(2) | N |  |  |
| 4 | day | nvarchar(2) | N |  |  |
| 5 | running | int | N |  |  |
| 6 | prefix | nvarchar(5) | Y |  |  |
| 7 | sufix | nvarchar(5) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_running_inbound_order | CLUSTERED | PK | running_id |  | 2/3/0/3 |

<a id="t_wms_sub_category"></a>
#### t_wms_sub_category

Rows: **0** · Size: 0 KB · Created: 2019-11-27 18:00:00 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sub_category_id | uniqueidentifier | N | PK |  |
| 2 | category_id | uniqueidentifier | Y | FK→t_wms_category.category_id |  |
| 3 | sub_category | nvarchar(50) | N |  |  |
| 4 | description | nvarchar(200) | Y |  |  |
| 5 | is_active | nvarchar(3) | N |  |  |
| 6 | create_by | nvarchar(25) | N |  |  |
| 7 | create_date | datetime | N |  |  |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_sub_category | CLUSTERED | PK | sub_category_id |  | 0/0/0/0 |

<a id="t_wms_supplier"></a>
#### t_wms_supplier

Rows: **214** · Size: 280 KB · Created: 2020-07-31 10:31:04 · Modified: 2024-12-03 15:12:30 · **HEAP**

Description: Stores information about suppliers/vendor used for receipt processing.

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | supplier_id | uniqueidentifier | N | PK | DEFAULT (newid()); Primary Key Identifier. (GUID) |
| 2 | supplier_code | nvarchar(40) | N |  | The supplier code used for identifying the supplier/vendor.  It is the human understandable code associated with the owner. |
| 3 | supplier_name | nvarchar(200) | N |  | Supplier/vendor Name |
| 4 | owner_id | uniqueidentifier | N | FK→t_wms_owner.owner_id |  |
| 5 | description | nvarchar(200) | Y |  | Description. |
| 6 | addr_line_1 | nvarchar(300) | Y |  | Address line 1 for the supplier/vendor.  This column is not required for all operations and is used primarily for reporting purposes. |
| 7 | addr_line_2 | nvarchar(300) | Y |  | Address line 2 for the supplier/vendor.  This column is not required for all operations and is used primarily for reporting purposes. |
| 8 | addr_line_3 | nvarchar(300) | Y |  | Address line 3 for the supplier/vendor.  This column is not required for all operations and is used primarily for reporting purposes. |
| 9 | city | nvarchar(100) | Y |  | City for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 10 | province | nvarchar(100) | Y |  | Province/state for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 11 | postal_code | nvarchar(50) | Y |  | Postal code for supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 12 | country_code | nvarchar(10) | Y |  | Country Code for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 13 | country_name | nvarchar(100) | Y |  | Country name for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 14 | phone | nvarchar(50) | Y |  | Phone number for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 15 | fax | nvarchar(50) | Y |  | Fax address for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 16 | email | nvarchar(200) | Y |  | Email address for the supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 17 | contact | nvarchar(200) | Y |  | Contact at eth supplier/vendor. This column is not required for all operations and is used primarily for reporting purposes. |
| 18 | category | nvarchar(50) | Y |  | Category for the supplier/vendor.  Used as a means for grouping the supplier/vendor. |
| 19 | priority | nvarchar(10) | Y |  | Priority of the supplier/vendor.  Note that it is a text column and would be sorted as a character rather than a number. |
| 20 | user_def1 | nvarchar(50) | Y |  |  |
| 21 | user_def2 | nvarchar(50) | Y |  |  |
| 22 | user_def3 | nvarchar(50) | Y |  |  |
| 23 | user_def4 | nvarchar(50) | Y |  |  |
| 24 | user_def5 | nvarchar(50) | Y |  |  |
| 25 | user_def6 | nvarchar(50) | Y |  |  |
| 26 | user_def7 | float | Y |  |  |
| 27 | user_def8 | float | Y |  |  |
| 28 | user_def9 | datetime | Y |  |  |
| 29 | user_def10 | datetime | Y |  |  |
| 30 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 31 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM'); User ID of the person that create the record. |
| 32 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 33 | update_by | nvarchar(25) | Y |  |  |
| 34 | update_date | datetime | Y |  |  |
| 35 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_wh_wms_supplier | NONCLUSTERED | PK | supplier_id |  | 388/0/0/0 |
| idx_wms_supplier | NONCLUSTERED |  | supplier_id |  | 56/217/0/0 |

Referenced by: `t_lims_halal`(supplier_id), `t_lims_manage_method_item`(supplier_id), `t_lims_transaction`(supplier_id), `t_wms_item_pm`(supplier_id), `t_wms_item_qa`(supplier_id), `t_wms_item_rm`(supplier_id)

<a id="t_wms_wh"></a>
#### t_wms_wh

Rows: **11** · Size: 288 KB · Created: 2019-11-27 17:56:40 · Modified: 2025-01-14 11:30:21 · **HEAP**

Description: This table is used to hold all of the warehouse master information in the system.

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | wh_master_id | uniqueidentifier | N | PK | DEFAULT (newid()); Primary Key Identifier. (GUID) |
| 2 | wh_id | nvarchar(25) | N |  | Warehouse ID |
| 3 | wh_name | nvarchar(50) | N |  | Name of the Warehouse |
| 4 | wh_group | nvarchar(50) | Y |  |  |
| 5 | description | nvarchar(200) | Y |  |  |
| 6 | addr_line_1 | nvarchar(300) | Y |  |  |
| 7 | addr_line_2 | nvarchar(300) | Y |  |  |
| 8 | addr_line_3 | nvarchar(300) | Y |  |  |
| 9 | city | nvarchar(50) | Y |  |  |
| 10 | province | nvarchar(50) | Y |  |  |
| 11 | postal_code | nvarchar(10) | Y |  |  |
| 12 | country_code | nvarchar(10) | Y |  |  |
| 13 | country_name | nvarchar(50) | Y |  |  |
| 14 | phone | nvarchar(50) | Y |  |  |
| 15 | fax | nvarchar(50) | Y |  |  |
| 16 | user_def1 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 17 | user_def2 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 18 | user_def3 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 19 | user_def4 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 20 | user_def5 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 21 | user_def6 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 22 | user_def7 | float | Y |  | User Defined Field for holding numeric information. |
| 23 | user_def8 | float | Y |  | User Defined Field for holding numeric information. |
| 24 | user_def9 | datetime | Y |  | User Defined Field for holding datetime information. |
| 25 | user_def10 | datetime | Y |  | User Defined Field for holding datetime information. |
| 26 | x_max | int | Y |  | DEFAULT ((0)) |
| 27 | y_max | int | Y |  | DEFAULT ((0)) |
| 28 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 29 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 30 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 31 | update_by | nvarchar(25) | Y |  |  |
| 32 | update_date | datetime | Y |  |  |
| 33 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| IX_t_wms_wh_name | NONCLUSTERED | UQ | wh_name |  | 0/0/0/0 |
| IX_t_wms_wh_id | NONCLUSTERED | UQ | wh_id |  | 0/0/0/0 |
| pk_t_wms_wh_master | NONCLUSTERED | PK | wh_master_id |  | 675/0/0/0 |

Referenced by: `t_com_config_printer_group`(wh_master_id), `t_lims_coa`(wh_master_id), `t_lims_transaction`(wh_master_id), `t_wms_item_bom`(wh_master_id), `t_wms_location`(wh_master_id), `t_wms_pick_area`(wh_master_id), `t_wms_wh_item`(wh_master_id), `t_wms_wh_user`(wh_master_id)

<a id="t_wms_wh_item"></a>
#### t_wms_wh_item

Rows: **947** · Size: 664 KB · Created: 2019-11-27 18:08:20 · Modified: 2024-12-03 15:12:36 · **HEAP**

Description: The table is used to hold all of the warehouse master information.

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | wh_item_master_id | uniqueidentifier | N | PK | DEFAULT (newid()); Identifier. (GUID) |
| 2 | wh_master_id | uniqueidentifier | N | FK→t_wms_wh.wh_master_id | Foreign Key Link to the Warehouse Table. |
| 3 | item_master_id | uniqueidentifier | N | FK→t_wms_item.item_master_id |  |
| 4 | pick_location | varchar(40) | Y |  |  |
| 5 | pick_area | varchar(40) | Y |  |  |
| 6 | interface_to_host | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 7 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 8 | create_date | datetime | Y |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | create_by | nvarchar(25) | Y |  | User ID of the person that create the record. |
| 10 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| IX_t_wms_wh_item_unique | NONCLUSTERED | UQ | wh_master_id,item_master_id |  | 274/669/0/0 |
| pk_t_wms_wh_item | NONCLUSTERED | PK | wh_item_master_id |  | 900/0/0/0 |

Referenced by: `t_lims_coa`(wh_item_master_id), `t_lims_transaction`(wh_item_master_id), `t_wms_item_bom`(wh_item_master_id), `t_wms_wh_item_line`(wh_item_master_id)

<a id="t_wms_wh_item_line"></a>
#### t_wms_wh_item_line

Rows: **74** · Size: 216 KB · Created: 2022-09-30 10:01:46 · Modified: 2024-11-19 14:04:25 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | wh_item_line_master_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_item_master_id | uniqueidentifier | N | FK→t_wms_wh_item.wh_item_master_id |  |
| 3 | combobox_item_id | uniqueidentifier | N | FK→t_com_combobox_item.combobox_item_id |  |
| 5 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 6 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 7 | create_by | nvarchar(25) | Y |  |  |
| 8 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| IX_t_wms_wh_item_line_unique | NONCLUSTERED | UQ | wh_item_master_id,combobox_item_id |  | 12/9/0/0 |
| pk_t_wms_wh_item_line | NONCLUSTERED | PK | wh_item_line_master_id |  | 0/0/0/0 |

<a id="t_wms_wh_item_packing_machine"></a>
#### t_wms_wh_item_packing_machine

Rows: **807** · Size: 200 KB · Created: 2022-10-17 13:37:47 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | wh_item_packing_machine_master_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | wh_item_master_id | uniqueidentifier | N |  |  |
| 3 | packing_machine_id | uniqueidentifier | N | FK→t_lims_packing_machine.packing_machine_id |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 5 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 6 | create_by | nvarchar(25) | Y |  |  |
| 7 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_wms_wh_item_packing_machine | CLUSTERED | PK | wh_item_packing_machine_master_id |  | 0/78/0/0 |

<a id="t_wms_wh_user"></a>
#### t_wms_wh_user

Rows: **453** · Size: 1,000 KB · Created: 2019-11-27 18:08:08 · Modified: 2024-10-29 11:27:48 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | wh_user_id | uniqueidentifier | N | PK FK→t_wms_wh_user.wh_user_id | DEFAULT (newid()) |
| 2 | wh_master_id | uniqueidentifier | N | FK→t_wms_wh.wh_master_id |  |
| 3 | user_id | nvarchar(25) | N |  |  |
| 4 | pick_area_id | uniqueidentifier | Y |  |  |
| 5 | intransit_location_id | uniqueidentifier | Y |  |  |
| 6 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| IX_t_wms_wh_user | NONCLUSTERED | UQ | wh_master_id,user_id |  | 296/48/0/0 |
| pk_t_wms_wh_user | NONCLUSTERED | PK | wh_user_id |  | 0/0/0/0 |
| idx_wms_wh_user_wh_master_id | NONCLUSTERED |  | wh_master_id |  | 0/0/0/0 |
| idx_wh_user_wh_master_id | NONCLUSTERED |  | wh_master_id |  | 0/0/0/0 |

Referenced by: `t_wms_wh_user`(wh_user_id)

### Module: NC - Non-conformance

<a id="t_nc_approval_route"></a>
#### t_nc_approval_route

Rows: **1** · Size: 72 KB · Created: 2024-01-25 20:09:26 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | approval_route_id | uniqueidentifier | N | PK |  |
| 2 | approval_route_name | nvarchar(100) | N |  |  |
| 3 | template_code | nvarchar(50) | N | FK→t_nc_template_format.template_code |  |
| 4 | description | nvarchar(255) | Y |  |  |
| 5 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 6 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_route | CLUSTERED | PK | approval_route_id |  | 1474/374/0/0 |

Referenced by: `t_nc_approval_route_level`(approval_route_id)

<a id="t_nc_approval_route_level"></a>
#### t_nc_approval_route_level

Rows: **13** · Size: 72 KB · Created: 2024-01-25 20:09:26 · Modified: 2026-11-02 17:38:56

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | approval_route_level_id | uniqueidentifier | N | PK |  |
| 2 | approval_route_id | uniqueidentifier | N | FK→t_nc_approval_route.approval_route_id |  |
| 3 | description | nvarchar(255) | Y |  |  |
| 4 | step | int | N |  |  |
| 5 | step_name | nvarchar(100) | Y |  |  |
| 6 | mapping_form_part | int | Y |  |  |
| 7 | is_approve | nvarchar(3) | N |  |  |
| 8 | is_reject | nvarchar(3) | N |  |  |
| 9 | is_revise | nvarchar(3) | N |  |  |
| 10 | is_acknowledge | nvarchar(3) | N |  |  |
| 11 | is_cancel | nvarchar(3) | N |  |  |
| 12 | is_assign | nvarchar(3) | N |  |  |
| 13 | is_condition | nvarchar(3) | N |  |  |
| 14 | is_send_mail | nvarchar(3) | N |  |  |
| 15 | is_check_request_by | nvarchar(3) | N |  |  |
| 16 | is_parallel_approve | nvarchar(3) | Y |  |  |
| 17 | is_require_handle_factory | varchar(3) | Y |  | DEFAULT ('NO'); ใช้ part 2 เนื่องจากตอนแรกกำหนดให้ handle อยู่ part เดียวกัน แต่มีการปรับว่าต้องมี handle เสมอ จึงใช้ flag นี้ในการเช็ค |
| 18 | is_mail_send_return | varchar(3) | Y |  | DEFAULT ('NO'); ใช้ part 2 เนื่องจากตอนแรกกำหนดให้ handle อยู่ part เดียวกัน แต่มีการปรับว่าต้องมี handle เสมอ จึงใช้ flag นี้ในการเช็ค |
| 19 | email_id_approve | uniqueidentifier | Y |  |  |
| 20 | email_id_reject | uniqueidentifier | Y |  |  |
| 21 | email_id_return | uniqueidentifier | Y |  |  |
| 22 | email_id_condition_approve | uniqueidentifier | Y |  |  |
| 23 | email_id_condition_reject | uniqueidentifier | Y |  |  |
| 24 | email_id_assign_approve | uniqueidentifier | Y |  |  |
| 25 | email_id_assign_reject | uniqueidentifier | Y |  |  |
| 26 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 27 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 28 | update_by | nvarchar(25) | Y |  |  |
| 29 | update_date | datetime | Y |  |  |
| 30 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 31 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES') |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_approval_route_level | CLUSTERED | PK | approval_route_level_id |  | 5210/16775/0/2 |

Referenced by: `t_nc_approval_route_level_condition`(approval_route_level_id), `t_nc_approval_route_level_detail`(approval_route_level_id)

<a id="t_nc_approval_route_level_condition"></a>
#### t_nc_approval_route_level_condition

Rows: **126** · Size: 200 KB · Created: 2024-01-25 20:09:26 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | approval_route_level_condition_id | uniqueidentifier | N | PK |  |
| 2 | approval_route_level_id | uniqueidentifier | N | FK→t_nc_approval_route_level.approval_route_level_id |  |
| 3 | condition_code | nvarchar(50) | N |  |  |
| 4 | condition_name | nvarchar(255) | N |  |  |
| 5 | condition_sequence | int | Y |  |  |
| 6 | division | nvarchar(50) | N |  |  |
| 7 | position | nvarchar(50) | N |  |  |
| 8 | condition_next_sequence | int | Y |  |  |
| 9 | condition_next_status | nvarchar(50) | Y |  |  |
| 10 | approve_email_template_id | uniqueidentifier | Y |  |  |
| 11 | condition_back_sequence | int | Y |  |  |
| 12 | condition_back_status | nvarchar(50) | Y |  |  |
| 13 | reject_email_template_id | uniqueidentifier | Y |  |  |
| 14 | end_step | int | Y |  |  |
| 15 | approve_sequence | int | Y |  |  |
| 16 | is_approve | nvarchar(3) | N |  |  |
| 17 | is_reject | nvarchar(3) | N |  |  |
| 18 | is_revise | nvarchar(3) | N |  |  |
| 19 | is_acknowledge | nvarchar(3) | N |  |  |
| 20 | is_assign | nvarchar(3) | Y |  |  |
| 21 | is_send_mail | nvarchar(3) | N |  |  |
| 22 | is_approve_department | nvarchar(3) | Y |  |  |
| 23 | email_id_assign_to | uniqueidentifier | Y |  |  |
| 24 | email_id_send_back | uniqueidentifier | Y |  |  |
| 25 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 26 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 27 | update_by | nvarchar(25) | Y |  |  |
| 28 | update_date | datetime | Y |  |  |
| 29 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_approval_route_level_condition | CLUSTERED | PK | approval_route_level_condition_id |  | 273/12988/0/7 |

<a id="t_nc_approval_route_level_detail"></a>
#### t_nc_approval_route_level_detail

Rows: **17** · Size: 72 KB · Created: 2024-01-25 20:09:26 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | approval_route_level_detail_id | uniqueidentifier | N | PK |  |
| 2 | approval_route_level_id | uniqueidentifier | N | FK→t_nc_approval_route_level.approval_route_level_id |  |
| 3 | level_detail_next_step | int | Y |  |  |
| 4 | level_detail_next_status | nvarchar(50) | Y |  |  |
| 5 | level_detail_back_step | int | Y |  |  |
| 6 | level_detail_back_status | nvarchar(50) | Y |  |  |
| 7 | division | nvarchar(50) | Y |  |  |
| 8 | position | nvarchar(50) | Y |  |  |
| 9 | is_request | nvarchar(3) | N |  |  |
| 10 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 11 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 12 | update_by | nvarchar(25) | Y |  |  |
| 13 | update_date | datetime | Y |  |  |
| 14 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 15 | mapping_signature_field | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_approval_route_level_detail | CLUSTERED | PK | approval_route_level_detail_id |  | 130/3953/0/0 |

<a id="t_nc_building"></a>
#### t_nc_building

Rows: **13** · Size: 72 KB · Created: 2024-01-24 16:30:16 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | building_code | nvarchar(50) | N | PK |  |
| 2 | building_name | nvarchar(250) | N |  |  |
| 3 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 4 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 5 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 6 | update_by | nvarchar(25) | Y |  |  |
| 7 | update_date | datetime | Y |  |  |
| 8 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_building | CLUSTERED | PK | building_code |  | 89/6851/0/0 |

Referenced by: `t_nc_user_position`(building_code)

<a id="t_nc_com_combobox_item"></a>
#### t_nc_com_combobox_item

Rows: **130** · Size: 200 KB · Created: 2024-01-24 16:30:16 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | combobox_item_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | group_name | varchar(50) | N |  |  |
| 3 | value_member | nvarchar(50) | N |  |  |
| 4 | display_member | nvarchar(50) | N |  |  |
| 5 | description | nvarchar(255) | Y |  |  |
| 6 | display_sequence | int | Y |  |  |
| 7 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 8 | create_by | nvarchar(25) | N |  | DEFAULT (N'System') |
| 9 | create_datetime | datetime | N |  | DEFAULT (getdate()) |
| 10 | update_by | nvarchar(25) | Y |  |  |
| 11 | update_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | N |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_com_combobox_item | CLUSTERED | PK | combobox_item_id |  | 21/6525/0/10 |

<a id="t_nc_condition"></a>
#### t_nc_condition

Rows: **8** · Size: 72 KB · Created: 2024-01-25 20:10:34 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | condition_code | nvarchar(50) | N | PK |  |
| 2 | condition_name | nvarchar(255) | N |  |  |
| 3 | description | nvarchar(250) | Y |  |  |
| 4 | template_code | nvarchar(50) | N | FK→t_nc_template_format.template_code |  |
| 5 | is_approve | nvarchar(3) | N |  | Valid values are : YES : Active,  NO : InActive |
| 6 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_condition | CLUSTERED | PK | condition_code |  | 11703/308/0/0 |

<a id="t_nc_document"></a>
#### t_nc_document

Rows: **212** · Size: 200 KB · Created: 2024-01-25 20:19:35 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | document_id | uniqueidentifier | N | PK |  |
| 2 | document_number | nvarchar(50) | N |  |  |
| 3 | issue_date | datetime | N |  |  |
| 4 | document_status | varchar(50) | Y |  |  |
| 5 | is_raw_material | bit | Y |  |  |
| 6 | is_packing_material | bit | Y |  |  |
| 7 | is_finished_product | bit | Y |  |  |
| 8 | is_returned_product | bit | Y |  |  |
| 9 | is_co_product | bit | Y |  |  |
| 10 | is_other | bit | Y |  |  |
| 11 | current_step | int | Y |  |  |
| 12 | request_division | nvarchar(50) | Y |  |  |
| 13 | request_position | nvarchar(50) | Y |  |  |
| 14 | trouble_id | uniqueidentifier | N | FK→t_nc_trouble.trouble_id |  |
| 15 | is_expire | bit | Y |  |  |
| 16 | last_action_date | datetime | Y |  |  |
| 17 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 18 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 19 | update_by | nvarchar(25) | Y |  |  |
| 20 | update_date | datetime | Y |  |  |
| 21 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 22 | progress_status | varchar(50) | Y |  | REQUEST WAITING APPROVE COMPLETE CANCEL |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_document | CLUSTERED | PK | document_id |  | 13884/8816/0/391 |

Referenced by: `t_nc_document_item_judgement`(document_id), `t_nc_document_item`(document_id)

<a id="t_nc_document_apporve"></a>
#### t_nc_document_apporve

Rows: **212** · Size: 9,232 KB · Created: 2024-01-25 20:19:35 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | approve_id | uniqueidentifier | N | PK |  |
| 2 | document_id | uniqueidentifier | N |  |  |
| 3 | document_number | nvarchar(50) | N |  |  |
| 4 | assign_approve_to | nvarchar(25) | Y |  |  |
| 5 | assign_approve_division | nvarchar(50) | Y |  |  |
| 6 | assign_approve_position | nvarchar(50) | Y |  |  |
| 7 | approve_status | nvarchar(50) | Y |  |  |
| 8 | approve_by | nvarchar(25) | Y |  |  |
| 9 | approve_signature | image | Y |  |  |
| 10 | approve_date | datetime | Y |  |  |
| 11 | approve_remark | nvarchar(500) | Y |  |  |
| 12 | approval_route_level_id | uniqueidentifier | N |  |  |
| 13 | approval_route_level_detail_id | uniqueidentifier | N |  |  |
| 14 | approval_route_level_condition_id | uniqueidentifier | N |  |  |
| 15 | current_condition | nvarchar(20) | Y |  |  |
| 16 | reject_by | nvarchar(25) | Y |  |  |
| 17 | reject_date | datetime | Y |  |  |
| 18 | reject_signature | image | Y |  |  |
| 19 | reject_remark | nvarchar(500) | Y |  |  |
| 20 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 21 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 22 | update_by | nvarchar(25) | Y |  |  |
| 23 | update_date | datetime | Y |  |  |
| 24 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 25 | assign_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_document_apporve | CLUSTERED | PK | approve_id |  | 4029/17887/0/397 |

Referenced by: `t_nc_document_apporve_detail`(approve_id)

<a id="t_nc_document_apporve_detail"></a>
#### t_nc_document_apporve_detail

Rows: **4,250** · Size: 48,976 KB · Created: 2024-01-25 20:19:35 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | approve_detail_id | uniqueidentifier | N | PK |  |
| 2 | approve_id | uniqueidentifier | N | FK→t_nc_document_apporve.approve_id |  |
| 3 | document_item_id | uniqueidentifier | Y |  |  |
| 4 | approve_division | nvarchar(50) | Y |  |  |
| 5 | approve_position | nvarchar(50) | Y |  |  |
| 6 | approve_status | nvarchar(50) | Y |  |  |
| 7 | approve_by | nvarchar(25) | Y |  |  |
| 8 | approve_signature | image | Y |  |  |
| 9 | approve_date | datetime | Y |  |  |
| 10 | approve_remark | nvarchar(255) | Y |  |  |
| 11 | approval_route_level_id | uniqueidentifier | N |  |  |
| 12 | approval_route_level_detail_id | uniqueidentifier | N |  |  |
| 13 | approval_route_level_condition_id | uniqueidentifier | N |  |  |
| 14 | assign_by | nvarchar(25) | Y |  |  |
| 15 | approve_by_division | nvarchar(50) | Y |  |  |
| 16 | approve_by_position | nvarchar(50) | Y |  |  |
| 17 | assign_by_signature | image | Y |  |  |
| 18 | assign_date | datetime | Y |  |  |
| 19 | reject_remark | nvarchar(500) | Y |  |  |
| 20 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 21 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 22 | update_by | nvarchar(25) | Y |  |  |
| 23 | update_date | datetime | Y |  |  |
| 24 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 25 | assign_remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_document_apporve_detail | CLUSTERED | PK | approve_detail_id |  | 2553/292491/0/1536 |

<a id="t_nc_document_import_file"></a>
#### t_nc_document_import_file

Rows: **945** · Size: 584 KB · Created: 2024-01-25 20:19:35 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | import_file_id | uniqueidentifier | N | PK |  |
| 2 | import_file_type | nvarchar(100) | N |  | Handle by Factory Consider by Technical Unit Consider by Business Unit |
| 3 | document_id | uniqueidentifier | N |  |  |
| 4 | document_number | nvarchar(50) | N |  |  |
| 5 | document_item_id | uniqueidentifier | Y |  |  |
| 6 | file_name | nvarchar(50) | N |  |  |
| 7 | file_upload_path | nvarchar(250) | Y |  |  |
| 8 | link_url | nvarchar(max) | Y |  |  |
| 9 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 10 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 11 | update_by | nvarchar(25) | Y |  |  |
| 12 | update_date | datetime | Y |  |  |
| 13 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_document_import_file | CLUSTERED | PK | import_file_id |  | 88/468/0/88 |

<a id="t_nc_document_item"></a>
#### t_nc_document_item

Rows: **405** · Size: 1,296 KB · Created: 2024-01-25 20:19:35 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | document_item_id | uniqueidentifier | N | PK |  |
| 2 | document_id | uniqueidentifier | N | FK→t_nc_document.document_id |  |
| 3 | document_number | nvarchar(50) | N |  |  |
| 4 | item_master_id | uniqueidentifier | N |  |  |
| 5 | item_number | nvarchar(50) | N |  |  |
| 6 | item_description | nvarchar(200) | Y |  |  |
| 7 | issue_quantity | float | Y |  |  |
| 8 | lot_number | nvarchar(50) | Y |  |  |
| 9 | uom | nvarchar(50) | Y |  |  |
| 10 | size | nvarchar(50) | Y |  |  |
| 11 | supplier_name | nvarchar(255) | Y |  |  |
| 12 | receiving_date | date | Y |  |  |
| 13 | production_date | date | Y |  |  |
| 14 | packing_date | date | Y |  |  |
| 15 | mfg_date | date | Y |  |  |
| 16 | returned_by | nvarchar(50) | Y |  |  |
| 17 | keeping_place | nvarchar(50) | Y |  |  |
| 18 | reference_no | nvarchar(50) | Y |  |  |
| 19 | other | nvarchar(500) | Y |  |  |
| 20 | detail | nvarchar(max) | Y |  |  |
| 21 | is_handle_by_factory | bit | Y |  |  |
| 22 | handle_by_factory_remark | nvarchar(max) | Y |  |  |
| 23 | handle_by_factory_assign_to | nvarchar(25) | Y |  |  |
| 24 | is_consider_by_technical_unit | bit | Y |  |  |
| 25 | consider_by_technical_unit_remark | nvarchar(max) | Y |  |  |
| 26 | consider_by_technical_unit_assign_to | nvarchar(25) | Y |  |  |
| 27 | consider_by_technical_unit_assign_to_department | nvarchar(50) | Y |  |  |
| 28 | consider_by_technical_unit_assign_to_division | nvarchar(50) | Y |  |  |
| 29 | is_consider_by_technical_unit_department_approved | bit | Y |  |  |
| 30 | is_consider_by_business_unit | bit | Y |  |  |
| 31 | consider_by_business_unit_remark | nvarchar(max) | Y |  |  |
| 32 | consider_by_business_unit_assign_to | nvarchar(25) | Y |  |  |
| 33 | consider_by_business_unit_assign_to_department | nvarchar(50) | Y |  |  |
| 34 | consider_by_business_unit_assign_to_division | nvarchar(50) | Y |  |  |
| 35 | is_consider_by_business_unit_department_approved | bit | Y |  |  |
| 36 | is_internal_judgement | bit | Y |  |  |
| 37 | is_request_special_concession | bit | Y |  |  |
| 38 | special_concession_qty | float | Y |  |  |
| 39 | is_request_special_concession_opt1 | bit | Y |  |  |
| 40 | is_request_special_concession_opt2 | bit | Y |  |  |
| 41 | is_request_special_concession_opt3 | bit | Y |  |  |
| 42 | is_request_special_concession_opt4 | bit | Y |  |  |
| 43 | request_special_concession_remark | nvarchar(max) | Y |  |  |
| 44 | nc_qmr_approve_by | nvarchar(25) | Y |  |  |
| 45 | nc_qmr_approve_signature | image | Y |  |  |
| 46 | nc_qmr_approve_date | datetime | Y |  |  |
| 47 | reject_remark | nvarchar(max) | Y |  |  |
| 48 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 49 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 50 | update_by | nvarchar(25) | Y |  |  |
| 51 | update_date | datetime | Y |  |  |
| 52 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 53 | is_complete | bit | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_document_item | CLUSTERED | PK | document_item_id |  | 1923/17543/0/322 |

Referenced by: `t_nc_document_item_judgement`(document_item_id)

<a id="t_nc_document_item_judgement"></a>
#### t_nc_document_item_judgement

Rows: **383** · Size: 328 KB · Created: 2024-01-25 20:19:36 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | document_item_judgement_id | uniqueidentifier | N | PK |  |
| 2 | document_item_id | uniqueidentifier | N | FK→t_nc_document_item.document_item_id |  |
| 3 | document_id | uniqueidentifier | N | FK→t_nc_document.document_id |  |
| 4 | document_number | nvarchar(50) | N |  |  |
| 5 | judgement_name | nvarchar(255) | N |  |  |
| 6 | quantity | float | Y |  |  |
| 7 | cost | float | Y |  |  |
| 8 | judgement_reason | nvarchar(500) | Y |  |  |
| 9 | judgement_remark | nvarchar(500) | Y |  |  |
| 10 | nc_reason | nvarchar(500) | Y |  |  |
| 11 | nc_remark | nvarchar(500) | Y |  |  |
| 12 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 13 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 14 | update_by | nvarchar(25) | Y |  |  |
| 15 | update_date | datetime | Y |  |  |
| 16 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_document_item_judgement | CLUSTERED | PK | document_item_judgement_id |  | 430/3552/0/140 |

<a id="t_nc_document_item_judgement_building"></a>
#### t_nc_document_item_judgement_building

Rows: **331** · Size: 136 KB · Created: 2024-01-25 20:19:36 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | document_item_judgement_building_id | uniqueidentifier | N | PK |  |
| 2 | document_item_judgement_id | uniqueidentifier | N |  |  |
| 3 | nc_building | nvarchar(50) | Y |  |  |
| 4 | quantity | float | Y |  |  |
| 5 | judgement_reason | nvarchar(500) | Y |  |  |
| 6 | judgement_remark | nvarchar(500) | Y |  |  |
| 7 | start_date | date | Y |  |  |
| 8 | finish_date | date | Y |  |  |
| 9 | nc_reason | nvarchar(500) | Y |  |  |
| 10 | nc_remark | nvarchar(500) | Y |  |  |
| 11 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 12 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 13 | update_by | nvarchar(25) | Y |  |  |
| 14 | update_date | datetime | Y |  |  |
| 15 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_document_item_judgement_building | CLUSTERED | PK | document_item_judgement_building_id |  | 76/2755/0/56 |

<a id="t_nc_document_item_judgement_building_approve"></a>
#### t_nc_document_item_judgement_building_approve

Rows: **631** · Size: 3,344 KB · Created: 2024-01-25 20:19:36 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | document_item_judgement_building_approve_id | uniqueidentifier | N | PK |  |
| 2 | document_item_judgement_building_id | uniqueidentifier | N |  |  |
| 3 | document_item_judgement_id | uniqueidentifier | N |  |  |
| 4 | approve_part_type | nvarchar(25) | Y |  | PART3_CONCLUSION PART4_NC VERIFICATION |
| 5 | approve_by | nvarchar(25) | Y |  |  |
| 6 | approve_signature | image | Y |  |  |
| 7 | approve_date | datetime | Y |  |  |
| 8 | approve_department | nvarchar(50) | Y |  |  |
| 9 | approve_division | nvarchar(50) | Y |  |  |
| 10 | approve_position | nvarchar(50) | Y |  |  |
| 11 | approve_sequence | int | Y |  |  |
| 12 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 13 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 14 | update_by | nvarchar(25) | Y |  |  |
| 15 | update_date | datetime | Y |  |  |
| 16 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_document_item_judgement_building_approve | CLUSTERED | PK | document_item_judgement_building_approve_id |  | 228/1485/0/228 |

<a id="t_nc_email_sending_repository"></a>
#### t_nc_email_sending_repository

Rows: **0** · Size: 0 KB · Created: 2024-01-24 16:30:16 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | id | int | N | PK | IDENTITY; รหัส Email Template PK |
| 2 | machine_name | nvarchar(255) | N |  | ชื่อเครื่อง Client ที่ทำการบันทึก |
| 3 | send_status | nvarchar(50) | N |  | DEFAULT (N'PENDING'); สถานะการส่ง Mail |
| 4 | result_message | ntext | Y |  | ผลการส่ง Mail |
| 5 | email_template_id | uniqueidentifier | Y |  | รหัส Email Template PK |
| 6 | email_to | ntext | Y |  | รายชื่อ Email ที่จะส่งถึง |
| 7 | email_cc | ntext | Y |  | รายชื่อ Email ที่จะสำเนาส่ง |
| 8 | email_subject | nvarchar(max) | Y |  | หัวข้อ Mail |
| 9 | email_title | nvarchar(max) | Y |  | Title สำหรับใส่เนื้อหาตาราง 1 |
| 10 | email_body_1 | nvarchar(max) | Y |  | SQL Command สำหรับดึงข้อมูลมาแสดงใน Mail 1 |
| 11 | email_body_2 | nvarchar(max) | Y |  |  |
| 12 | email_attachment_file_path | ntext | Y |  | Path สำหรับในการเก็บ File Attachment File |
| 13 | document_id | uniqueidentifier | N |  |  |
| 14 | document_number | nvarchar(50) | N |  |  |
| 15 | approval_route_id | uniqueidentifier | Y |  |  |
| 16 | approval_route_level_id | uniqueidentifier | Y |  |  |
| 17 | approval_route_level_condition_id | uniqueidentifier | Y |  |  |
| 18 | approval_route_level_detail_id | uniqueidentifier | Y |  |  |
| 19 | level_step | nvarchar(50) | Y |  |  |
| 20 | mailitem_id | int | Y |  |  |
| 21 | send_date | datetime | Y |  |  |
| 22 | create_by | nvarchar(50) | N |  | ผู้บันทึกเอกสาร |
| 23 | create_date | datetime | N |  | วันที่บันทึกเอกสาร |
| 24 | rowversion | timestamp | N |  | version control ของ Row Entity Data |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_email_sending_repository | CLUSTERED | PK | id |  | 0/0/0/0 |

<a id="t_nc_email_template"></a>
#### t_nc_email_template

Rows: **1** · Size: 72 KB · Created: 2024-01-24 16:30:16 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | email_template_id | uniqueidentifier | N | PK | รหัส Email Template PK |
| 2 | email_template_name | nvarchar(255) | Y |  | ชื่อ Template |
| 3 | smtp_server | nvarchar(1000) | Y |  | ชื่อเครื่อง STMP Server ที่ใช้สำหรับส่ง Mail |
| 4 | smtp_port | int | Y |  | หมายเลข Port STMP Server |
| 5 | is_smtp_enable_ssl | nvarchar(3) | Y |  | กำหนดให้สามารถเปิดใช้งาน SSL |
| 6 | email_username_sender | nvarchar(1000) | Y |  | User name สำหรับใช้ในการส่ง Mail |
| 7 | email_password_encode_sender | nvarchar(255) | Y |  | Password สำหรับใช้ในการส่ง Mail |
| 8 | email_sender | varchar(8000) | Y |  | Email ผู้ส่ง |
| 9 | email_subject | nvarchar(4000) | Y |  | หัวข้อ Mail |
| 10 | email_to | nvarchar(4000) | Y |  | รายชื่อ Email ที่จะส่งถึง |
| 11 | email_cc | nvarchar(4000) | Y |  | รายชื่อ Email ที่จะสำเนาส่ง |
| 12 | email_bcc | nvarchar(4000) | Y |  | รายชื่อ Email ที่จะสำเนาส่ง |
| 13 | email_html_body_header | nvarchar(4000) | Y |  | Body Header สำหรับใส่เนื้อหา Mail |
| 14 | email_html_body_footer | nvarchar(4000) | Y |  | Body Footer สำหรับใส่เนื้อหา Mail |
| 15 | email_title_table_body1 | nvarchar(4000) | Y |  | Title สำหรับใส่เนื้อหาตาราง 1 |
| 16 | email_sql_table_body1 | nvarchar(4000) | Y |  | SQL Command สำหรับดึงข้อมูลมาแสดงใน Mail 1 |
| 17 | email_title_table_body2 | nvarchar(4000) | Y |  | Title สำหรับใส่เนื้อหาตาราง 2 |
| 18 | email_sql_table_body2 | nvarchar(4000) | Y |  | SQL Command สำหรับดึงข้อมูลมาแสดงใน Mail 2 |
| 19 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 20 | create_by | nvarchar(50) | N |  | ผู้บันทึกเอกสาร |
| 21 | create_date | datetime | N |  | วันที่บันทึกเอกสาร |
| 22 | update_by | nvarchar(50) | Y |  | ปรับปรุงเอกสารโดย |
| 23 | update_date | datetime | Y |  | วันที่ปรับปรุงเอกสาร |
| 24 | rowversion | timestamp | N |  | version control ของ Row Entity Data |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_sys_email_template | CLUSTERED | PK | email_template_id |  | 6/6/0/1 |

<a id="t_nc_template_format"></a>
#### t_nc_template_format

Rows: **1** · Size: 72 KB · Created: 2024-01-24 16:30:16 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | template_code | nvarchar(50) | N | PK |  |
| 2 | template_name | nvarchar(250) | N |  |  |
| 3 | description | nvarchar(250) | Y |  |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_template_format | CLUSTERED | PK | template_code |  | 168/148/0/0 |

Referenced by: `t_nc_approval_route`(template_code), `t_nc_condition`(template_code)

<a id="t_nc_trouble"></a>
#### t_nc_trouble

Rows: **33** · Size: 72 KB · Created: 2024-01-24 16:30:16 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | trouble_id | uniqueidentifier | N | PK |  |
| 2 | trouble_code | nvarchar(50) | N |  |  |
| 3 | trouble_name | nvarchar(250) | Y |  |  |
| 4 | trouble_description | nvarchar(250) | Y |  |  |
| 5 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 6 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_trouble | CLUSTERED | PK | trouble_id |  | 1349/2206/0/0 |

Referenced by: `t_nc_document`(trouble_id)

<a id="t_nc_uom"></a>
#### t_nc_uom

Rows: **8** · Size: 72 KB · Created: 2024-01-24 16:30:17 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | uom_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | uom | nvarchar(50) | Y |  |  |
| 3 | description | nvarchar(200) | Y |  | Description. |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM'); User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_uom | CLUSTERED | PK | uom_id |  | 0/2479/0/0 |

<a id="t_nc_user_department"></a>
#### t_nc_user_department

Rows: **20** · Size: 208 KB · Created: 2024-01-25 20:15:28 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | department_id | uniqueidentifier | N | PK |  |
| 2 | user_id | nvarchar(25) | N |  |  |
| 3 | department | nvarchar(50) | N |  |  |
| 4 | email | nvarchar(50) | Y |  |  |
| 5 | signature | image | Y |  |  |
| 6 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_user_department | CLUSTERED | PK | department_id |  | 14/219/0/8 |

<a id="t_nc_user_position"></a>
#### t_nc_user_position

Rows: **99** · Size: 1,680 KB · Created: 2024-01-25 20:15:28 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | mapping_user_id | uniqueidentifier | N | PK |  |
| 2 | user_id | nvarchar(25) | N |  |  |
| 3 | building_code | nvarchar(50) | N | FK→t_nc_building.building_code |  |
| 4 | department | nvarchar(50) | Y |  |  |
| 5 | division | nvarchar(50) | N |  |  |
| 6 | position | nvarchar(50) | N |  |  |
| 7 | email | nvarchar(50) | Y |  |  |
| 8 | description | nvarchar(255) | Y |  |  |
| 9 | signature | image | Y |  |  |
| 10 | is_full_access | nvarchar(3) | N |  | DEFAULT (N'NO'); Valid values are : YES : Active,  NO : InActive |
| 11 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 12 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 13 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 14 | update_by | nvarchar(25) | Y |  |  |
| 15 | update_date | datetime | Y |  |  |
| 16 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_nc_user_position | CLUSTERED | PK | mapping_user_id |  | 21/18560/0/8 |

### Module: Special Test - Swab/Waste-water lab

<a id="t_st_sw_lab_chemical_bod"></a>
#### t_st_sw_lab_chemical_bod

Rows: **5** · Size: 72 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 11 | bod_sample_volume | float | Y |  |  |
| 12 | bod_dilution | float | Y |  |  |
| 13 | bod_do_meter_no | float | Y |  |  |
| 14 | bod_incubator_no | float | Y |  |  |
| 15 | bod_standard_bottle_in | datetime | Y |  |  |
| 16 | bod_standard_bottle_out | datetime | Y |  |  |
| 17 | bod_standard_bottle_no | float | Y |  |  |
| 18 | bod_standard_volume | float | Y |  |  |
| 19 | bod_standard_dilution | float | Y |  |  |
| 20 | bod_standard_do0_value | float | Y |  |  |
| 21 | bod_standard_do0_temp | float | Y |  |  |
| 22 | bod_standard_do5_value | float | Y |  |  |
| 23 | bod_standard_do5_temp | float | Y |  |  |
| 24 | bod_standard_do_diff | float | Y |  |  |
| 25 | bod_standard_calculate_value | float | Y |  |  |
| 26 | bod_sample_bottle_no | float | Y |  |  |
| 27 | bod_sample_do0_value | float | Y |  |  |
| 28 | bod_sample_do0_temp | float | Y |  |  |
| 29 | bod_sample_do5_value | float | Y |  |  |
| 30 | bod_sample_do5_temp | float | Y |  |  |
| 31 | bod_sample_do_diff | float | Y |  |  |
| 32 | bod_sample_calculate_value | float | Y |  |  |
| 33 | bod_blank_bottle_no | float | Y |  |  |
| 34 | bod_blank_volume | float | Y |  |  |
| 35 | bod_blank_dilution | float | Y |  |  |
| 36 | bod_blank_do0_value | float | Y |  |  |
| 37 | bod_blank_do0_temp | float | Y |  |  |
| 38 | bod_blank_do5_value | float | Y |  |  |
| 39 | bod_blank_do5_temp | float | Y |  |  |
| 40 | bod_blank_do_diff | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_chemical_bod | CLUSTERED | PK | chemical_lab_id |  | 0/4/0/0 |

<a id="t_st_sw_lab_chemical_cod"></a>
#### t_st_sw_lab_chemical_cod

Rows: **5** · Size: 72 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 11 | cod_sample_volume | float | Y |  |  |
| 12 | cod_dilution | float | Y |  |  |
| 13 | cod_curve_0 | float | Y |  |  |
| 14 | cod_curve_15 | float | Y |  |  |
| 15 | cod_curve_30 | float | Y |  |  |
| 16 | cod_curve_45 | float | Y |  |  |
| 17 | cod_curve_60 | float | Y |  |  |
| 18 | cod_curve_90 | float | Y |  |  |
| 19 | cod_curve_r2 | float | Y |  |  |
| 20 | cod_standard_volume | float | Y |  |  |
| 21 | cod_standard_dilution | float | Y |  |  |
| 22 | cod_standard_ml_tested | float | Y |  |  |
| 23 | cod_standard_1 | float | Y |  |  |
| 24 | cod_standard_2 | float | Y |  |  |
| 25 | cod_standard_3 | float | Y |  |  |
| 26 | cod_standard_avg | float | Y |  |  |
| 27 | cod_sample_ml_tested | float | Y |  |  |
| 28 | cod_tube1_1 | float | Y |  |  |
| 29 | cod_tube1_2 | float | Y |  |  |
| 30 | cod_tube1_3 | float | Y |  |  |
| 31 | cod_tube1_avg | float | Y |  |  |
| 32 | cod_tube2_1 | float | Y |  |  |
| 33 | cod_tube2_2 | float | Y |  |  |
| 34 | cod_tube2_3 | float | Y |  |  |
| 35 | cod_tube2_avg | float | Y |  |  |
| 36 | cod_tube_avg | float | Y |  |  |
| 37 | cod_calculate_value | float | Y |  |  |
| 38 | cod_percent_value | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_chemical_cod | CLUSTERED | PK | chemical_lab_id |  | 0/4/0/0 |

<a id="t_st_sw_lab_chemical_ds"></a>
#### t_st_sw_lab_chemical_ds

Rows: **5** · Size: 72 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 11 | ds_sample | float | Y |  |  |
| 12 | ds_no1_crusible_no | float | Y |  |  |
| 13 | ds_no1_crusible_weight | float | Y |  |  |
| 14 | ds_no1_crusible_sample_weight | float | Y |  |  |
| 15 | ds_no1_ppm_value | float | Y |  |  |
| 16 | ds_no2_crusible_no | float | Y |  |  |
| 17 | ds_no2_crusible_weight | float | Y |  |  |
| 18 | ds_no2_crusible_sample_weight | float | Y |  |  |
| 19 | ds_no2_ppm_value | float | Y |  |  |
| 20 | ds_ppm_avg | float | Y |  |  |
| 21 | ds_final_result | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_chemical_ds | CLUSTERED | PK | chemical_lab_id |  | 0/4/0/0 |

<a id="t_st_sw_lab_chemical_ntg"></a>
#### t_st_sw_lab_chemical_ntg

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 11 | ntg_machine_name | nvarchar(50) | Y |  |  |
| 12 | ntg_sample | float | Y |  |  |
| 13 | ntg_concentration | float | Y |  |  |
| 14 | ntg_blank | float | Y |  |  |
| 15 | ntg_h2so4 | float | Y |  |  |
| 16 | ntg_ppm_value | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_chemical_ntg | CLUSTERED | PK | chemical_lab_id |  | 0/4/0/0 |

<a id="t_st_sw_lab_chemical_oil"></a>
#### t_st_sw_lab_chemical_oil

Rows: **5** · Size: 72 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 11 | oil_analyzer_no | nchar(10) | Y |  |  |
| 12 | oil_standard_value | float | Y |  |  |
| 13 | oil_standard_ppm_value | float | Y |  |  |
| 14 | oil_sample_volume | float | Y |  |  |
| 15 | oil_dilution | float | Y |  |  |
| 16 | oil_sample_value | float | Y |  |  |
| 17 | oil_sample_ppm_value | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_chemical_oil | CLUSTERED | PK | chemical_lab_id |  | 0/4/0/0 |

<a id="t_st_sw_lab_chemical_ph"></a>
#### t_st_sw_lab_chemical_ph

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 11 | ph_meter_number | nvarchar(20) | Y |  |  |
| 12 | ph_value | float | Y |  |  |
| 13 | ph_temp | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_chemical_ph | CLUSTERED | PK | chemical_lab_id |  | 0/4/0/0 |

<a id="t_st_sw_lab_chemical_ss"></a>
#### t_st_sw_lab_chemical_ss

Rows: **5** · Size: 72 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 11 | ss_sample | float | Y |  |  |
| 12 | ss_no1_paper_no | float | Y |  |  |
| 13 | ss_no1_paper_weight | float | Y |  |  |
| 14 | ss_no1_paper_sample_weight | float | Y |  |  |
| 15 | ss_no1_ppm_value | float | Y |  |  |
| 16 | ss_no2_paper_no | float | Y |  |  |
| 17 | ss_no2_paper_weight | float | Y |  |  |
| 18 | ss_no2_paper_sample_weight | float | Y |  |  |
| 19 | ss_no2_ppm_value | float | Y |  |  |
| 20 | ss_ppm_avg | float | Y |  |  |
| 21 | ss_final_result | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_chemical_ss | CLUSTERED | PK | chemical_lab_id |  | 0/4/0/0 |

<a id="t_st_sw_lab_microbio_bacillus"></a>
#### t_st_sw_lab_microbio_bacillus

Rows: **36** · Size: 72 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | bcl_myp_colony_count_1 | float | Y |  |  |
| 11 | bcl_myp_colony_count_2 | float | Y |  |  |
| 12 | bcl_myp_use_colony_count_1 | float | Y |  |  |
| 13 | bcl_myp_use_colony_count_2 | float | Y |  |  |
| 14 | bcl_tsba_colony_count_1 | float | Y |  |  |
| 15 | bcl_tsba_colony_count_2 | float | Y |  |  |
| 16 | bcl_calculate_value_1 | float | Y |  |  |
| 17 | bcl_calculate_value_2 | float | Y |  |  |
| 18 | bcl_volume_buffer | float | Y |  |  |
| 19 | bcl_dilution | float | Y |  |  |
| 20 | bcl_calculate_result | float | Y |  |  |
| 21 | bcl_interprete_value | nvarchar(20) | Y |  |  |
| 22 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_bacillus | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_clostridium"></a>
#### t_st_sw_lab_microbio_clostridium

Rows: **36** · Size: 72 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | ctd_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_clostridium | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_clostridium_water"></a>
#### t_st_sw_lab_microbio_clostridium_water

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | ctdw_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_clostridium_water | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_coliform"></a>
#### t_st_sw_lab_microbio_coliform

Rows: **36** · Size: 72 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | coli_colony_count_1 | float | Y |  |  |
| 11 | coli_colony_count_2 | float | Y |  |  |
| 12 | coli_volume_buffer | float | Y |  |  |
| 13 | coli_dilution | float | Y |  |  |
| 14 | coli_calculate_value | float | Y |  |  |
| 15 | coli_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_coliform | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_coliform_hand"></a>
#### t_st_sw_lab_microbio_coliform_hand

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | colih_colony_count_1 | float | Y |  |  |
| 11 | colih_colony_count_2 | float | Y |  |  |
| 12 | colih_volume_buffer | float | Y |  |  |
| 13 | colih_dilution | float | Y |  |  |
| 14 | colih_calculate_value | float | Y |  |  |
| 15 | colih_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 17 | colih_plate_no | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_coliform_hand | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_coliform_mpn"></a>
#### t_st_sw_lab_microbio_coliform_mpn

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | clfm_positive_tube_1 | float | Y |  |  |
| 11 | clfm_positive_tube_2 | float | Y |  |  |
| 12 | clfm_positive_tube_3 | float | Y |  |  |
| 13 | clfm_interprete_value | nvarchar(20) | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_coliform_mpn_1 | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_ecoli"></a>
#### t_st_sw_lab_microbio_ecoli

Rows: **36** · Size: 72 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | ecl_colony_count_1 | float | Y |  |  |
| 11 | ecl_colony_count_2 | float | Y |  |  |
| 12 | ecl_volume_buffer | float | Y |  |  |
| 13 | ecl_dilution | float | Y |  |  |
| 14 | ecl_calculate_value | float | Y |  |  |
| 15 | ecl_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_ecoli | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_ecoli_hand"></a>
#### t_st_sw_lab_microbio_ecoli_hand

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | eclh_colony_count_1 | float | Y |  |  |
| 11 | eclh_colony_count_2 | float | Y |  |  |
| 12 | eclh_volume_buffer | float | Y |  |  |
| 13 | eclh_dilution | float | Y |  |  |
| 14 | eclh_calculate_value | float | Y |  |  |
| 15 | eclh_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 17 | eclh_plate_no | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_ecoli_hand | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_ecoli_mpn"></a>
#### t_st_sw_lab_microbio_ecoli_mpn

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | eclm_positive_tube_1 | float | Y |  |  |
| 11 | eclm_positive_tube_2 | float | Y |  |  |
| 12 | eclm_positive_tube_3 | float | Y |  |  |
| 13 | eclm_mpn | nvarchar(20) | Y |  |  |
| 14 | eclm_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_coliform_mpn | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_mpn_standard"></a>
#### t_st_sw_lab_microbio_mpn_standard

Rows: **24** · Size: 72 KB · Created: 2025-08-28 09:57:27 · Modified: 2025-08-28 09:57:27

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | mpn_id | uniqueidentifier | N | PK |  |
| 2 | pt1 | float | N |  |  |
| 3 | pt2 | float | N |  |  |
| 4 | pt3 | float | N |  |  |
| 5 | mpn | nvarchar(20) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_mpn_standard | CLUSTERED | PK | mpn_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_residue"></a>
#### t_st_sw_lab_microbio_residue

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | rcl_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_residue | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_salmonella"></a>
#### t_st_sw_lab_microbio_salmonella

Rows: **36** · Size: 72 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | sm_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_salmonella | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_salmonella_hand"></a>
#### t_st_sw_lab_microbio_salmonella_hand

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | smh_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 12 | smh_plate_no | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_salmonella_hand | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_salmonella_water"></a>
#### t_st_sw_lab_microbio_salmonella_water

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | smw_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_salmonella_water | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_stap"></a>
#### t_st_sw_lab_microbio_stap

Rows: **36** · Size: 72 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | stp_colony_count_1 | float | Y |  |  |
| 11 | stp_colony_count_2 | float | Y |  |  |
| 12 | stp_volume_buffer | float | Y |  |  |
| 13 | stp_dilution | float | Y |  |  |
| 14 | stp_calculate_value | float | Y |  |  |
| 15 | stp_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_stap | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_stap_hand"></a>
#### t_st_sw_lab_microbio_stap_hand

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:28

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | stph_colony_count_1 | float | Y |  |  |
| 11 | stph_colony_count_2 | float | Y |  |  |
| 12 | stph_volume_buffer | float | Y |  |  |
| 13 | stph_dilution | float | Y |  |  |
| 14 | stph_calculate_value | float | Y |  |  |
| 15 | stph_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 17 | stph_plate_no | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_stap_hand | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_stap_nd"></a>
#### t_st_sw_lab_microbio_stap_nd

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:29

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | stn_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_stap_nd | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_tpc"></a>
#### t_st_sw_lab_microbio_tpc

Rows: **36** · Size: 72 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:29

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | tpc_colony_count_1 | float | Y |  |  |
| 11 | tpc_colony_count_2 | float | Y |  |  |
| 12 | tpc_volume_buffer | float | Y |  |  |
| 13 | tpc_dilution | float | Y |  |  |
| 14 | tpc_calculate_value | float | Y |  |  |
| 15 | tpc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_tpc | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_tpc_air"></a>
#### t_st_sw_lab_microbio_tpc_air

Rows: **3** · Size: 72 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:29

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | tpca_colony_count | float | Y |  |  |
| 11 | tpca_interprete_value | nvarchar(20) | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_tpc_air | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_tpc_hand"></a>
#### t_st_sw_lab_microbio_tpc_hand

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:29

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | tpch_colony_count_1 | float | Y |  |  |
| 11 | tpch_colony_count_2 | float | Y |  |  |
| 12 | tpch_volume_buffer | float | Y |  |  |
| 13 | tpch_dilution | float | Y |  |  |
| 14 | tpch_calculate_value | float | Y |  |  |
| 15 | tpch_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |
| 17 | tch_plate_no | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_tpc_hand | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_tpc_water"></a>
#### t_st_sw_lab_microbio_tpc_water

Rows: **0** · Size: 0 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:29

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | tpcw_colony_count_1 | float | Y |  |  |
| 11 | tpcw_colony_count_2 | float | Y |  |  |
| 12 | tpcw_dilution | float | Y |  |  |
| 13 | tpcw_calculate_value | float | Y |  |  |
| 14 | tpcw_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_tpc_water | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_yeast_mold"></a>
#### t_st_sw_lab_microbio_yeast_mold

Rows: **36** · Size: 72 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:29

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | ym_colony_count_1 | float | Y |  |  |
| 11 | ym_colony_count_2 | float | Y |  |  |
| 12 | ym_volume_buffer | float | Y |  |  |
| 13 | ym_dilution | float | Y |  |  |
| 14 | ym_calculate_value | float | Y |  |  |
| 15 | ym_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_yeast_mold | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_st_sw_lab_microbio_yeast_mold_air"></a>
#### t_st_sw_lab_microbio_yeast_mold_air

Rows: **3** · Size: 72 KB · Created: 2025-08-28 09:57:28 · Modified: 2025-08-28 09:57:29

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y | FK→t_st_qaqc_scan.qaqc_scan_special_test_id |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | analysis_method_id | uniqueidentifier | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | yma_colony_count | float | Y |  |  |
| 11 | yma_interprete_value | nvarchar(20) | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y | FK→t_st_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_sw_lab_microbio_yeast_mold_air | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

### Module: Special Test - lab results

<a id="t_st_lab_chemical_fat"></a>
#### t_st_lab_chemical_fat

Rows: **0** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | fat_receiver_no | nvarchar(50) | Y |  |  |
| 10 | fat_receiver_weight | float | Y |  |  |
| 11 | fat_receiver_weight_before | float | Y |  |  |
| 12 | fat_receiver_weight_after | float | Y |  |  |
| 13 | fat_percent_value | float | Y |  |  |
| 14 | fat_beaker_no | nvarchar(50) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 16 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_chemical_fat | CLUSTERED | PK | chemical_lab_id |  | 0/12/0/0 |

<a id="t_st_lab_chemical_kf"></a>
#### t_st_lab_chemical_kf

Rows: **1** · Size: 72 KB · Created: 2026-10-29 09:48:16 · Modified: 2026-10-29 09:48:16

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  |  |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | kf_weight_1 | float | Y |  |  |
| 10 | kf_weight_2 | float | Y |  |  |
| 11 | kf_h2o_1 | float | Y |  |  |
| 12 | kf_h2o_2 | float | Y |  |  |
| 13 | kf_h2o_avg | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 15 | analysis_method_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_chemical_kf | CLUSTERED | PK | chemical_lab_id |  | 5/19/0/2 |

<a id="t_st_lab_chemical_lod"></a>
#### t_st_lab_chemical_lod

Rows: **232** · Size: 136 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | lod_receiver_no | nvarchar(50) | Y |  |  |
| 10 | lod_receiver_weight | float | Y |  |  |
| 11 | lod_receiver_weight_before | float | Y |  |  |
| 12 | lod_receiver_weight_after | float | Y |  |  |
| 13 | lod_percent_value | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 15 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_chemical_lod | CLUSTERED | PK | chemical_lab_id |  | 1/24/0/5 |

<a id="t_st_lab_chemical_moisture"></a>
#### t_st_lab_chemical_moisture

Rows: **0** · Size: 0 KB · Created: 2026-09-01 15:27:18 · Modified: 2026-09-01 15:27:18

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  |  |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | lod_receiver_no | nvarchar(50) | Y |  |  |
| 10 | lod_receiver_weight | float | Y |  |  |
| 11 | lod_receiver_weight_before | float | Y |  |  |
| 12 | lod_receiver_weight_after | float | Y |  |  |
| 13 | lod_percent_value | float | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 15 | analysis_method_id | uniqueidentifier | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_chemical_moisture | CLUSTERED | PK | chemical_lab_id |  | 8/15/0/5 |

<a id="t_st_lab_chemical_msg"></a>
#### t_st_lab_chemical_msg

Rows: **153** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | msg_sample | float | Y |  |  |
| 10 | msg_dilution | float | Y |  |  |
| 11 | msg_value_1 | float | Y |  |  |
| 12 | msg_value_2 | float | Y |  |  |
| 13 | msg_value_avg | float | Y |  |  |
| 14 | msg_percent_value | float | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 16 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_chemical_msg | CLUSTERED | PK | chemical_lab_id |  | 0/15/0/0 |

<a id="t_st_lab_chemical_nacl"></a>
#### t_st_lab_chemical_nacl

Rows: **128** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | mfg_date | date | Y |  |  |
| 10 | code | nvarchar(50) | Y |  |  |
| 11 | nacl_sample | float | Y |  |  |
| 12 | nacl_dilution_vf | float | Y |  |  |
| 13 | nacl_dilution_pp | float | Y |  |  |
| 14 | nacl_agno3 | float | Y |  |  |
| 15 | nacl_percent_value | float | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 17 | nacl_concentration | float | Y |  |  |
| 18 | nacl_electrode | float | Y |  |  |
| 19 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_chemical_nacl | CLUSTERED | PK | chemical_lab_id |  | 0/16/0/0 |

<a id="t_st_lab_chemical_ntg"></a>
#### t_st_lab_chemical_ntg

Rows: **0** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | ntg_sample | float | Y |  |  |
| 10 | ntg_normality_h2so4 | float | Y |  |  |
| 11 | ntg_blank | float | Y |  |  |
| 12 | ntg_h2so4 | float | Y |  |  |
| 13 | ntg_percent_value | float | Y |  |  |
| 14 | ntg_ppm_value | float | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 16 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_chemical_ntg | CLUSTERED | PK | chemical_lab_id |  | 0/12/0/0 |

<a id="t_st_lab_chemical_ph"></a>
#### t_st_lab_chemical_ph

Rows: **46** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | ph_value_1 | float | Y |  |  |
| 10 | ph_value_2 | float | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 12 | temp_value_1 | float | Y |  |  |
| 13 | temp_value_2 | float | Y |  |  |
| 14 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_chemical_ph | CLUSTERED | PK | chemical_lab_id |  | 0/13/0/0 |

<a id="t_st_lab_chemical_tsugar"></a>
#### t_st_lab_chemical_tsugar

Rows: **0** · Size: 0 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | tsugar_temperature_before | float | Y |  |  |
| 10 | tsugar_temperature_after | float | Y |  |  |
| 11 | tsugar_sample | float | Y |  |  |
| 12 | tsugar_dilution | float | Y |  |  |
| 13 | tsugar_na2s2o3 | float | Y |  |  |
| 14 | tsugar_blank | float | Y |  |  |
| 15 | tsugar_mg_glucose | float | Y |  |  |
| 16 | tsugar_percent_value | float | Y |  |  |
| 17 | tsugar_dilution_2 | float | Y |  |  |
| 18 | tsugar_ml_tested_1 | float | Y |  |  |
| 19 | tsugar_ml_tested_2 | float | Y |  |  |
| 20 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 21 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_chemical_tsugar | CLUSTERED | PK | chemical_lab_id |  | 0/12/0/0 |

<a id="t_st_lab_chemical_wa"></a>
#### t_st_lab_chemical_wa

Rows: **1** · Size: 72 KB · Created: 2026-11-10 11:28:14 · Modified: 2026-11-10 11:28:14

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  |  |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 10 | analysis_method_id | uniqueidentifier | Y |  |  |
| 11 | wa_value | float | Y |  |  |
| 12 | temp_value | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_chemical_wa | CLUSTERED | PK | chemical_lab_id |  | 5/18/0/2 |

<a id="t_st_lab_microbio_bacillus"></a>
#### t_st_lab_microbio_bacillus

Rows: **212** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | bcl_myp_colony_count_1 | float | Y |  |  |
| 10 | bcl_myp_colony_count_2 | float | Y |  |  |
| 11 | bcl_myp_use_colony_count_1 | float | Y |  |  |
| 12 | bcl_myp_use_colony_count_2 | float | Y |  |  |
| 13 | bcl_tsba_colony_count_1 | float | Y |  |  |
| 14 | bcl_tsba_colony_count_2 | float | Y |  |  |
| 15 | bcl_calculate_value_1 | float | Y |  |  |
| 16 | bcl_calculate_value_2 | float | Y |  |  |
| 17 | bcl_dilution | float | Y |  |  |
| 18 | bcl_interprete_value | nvarchar(20) | Y |  |  |
| 19 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 20 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_bacillus | CLUSTERED | PK | microbio_lab_id |  | 0/1/0/0 |

<a id="t_st_lab_microbio_c_perfringens_cfu"></a>
#### t_st_lab_microbio_c_perfringens_cfu

Rows: **74** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | cpfgc_colony_count_1 | float | Y |  |  |
| 10 | cpfgc_colony_count_2 | float | Y |  |  |
| 11 | cpfgc_dilution | float | Y |  |  |
| 12 | cpfgc_calculate_value | float | Y |  |  |
| 13 | cpfgc_interprete_value | nvarchar(20) | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 15 | cpfgc_colony_choose_1 | float | Y |  |  |
| 16 | cpfgc_colony_choose_2 | float | Y |  |  |
| 17 | cpfgc_colony_use_1 | float | Y |  |  |
| 18 | cpfgc_colony_use_2 | float | Y |  |  |
| 19 | cpfgc_calculate_value_1 | float | Y |  |  |
| 20 | cpfgc_calculate_value_2 | float | Y |  |  |
| 21 | cpfgc_sample | float | Y |  |  |
| 22 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_c_perfringens_cfu | CLUSTERED | PK | microbio_lab_id |  | 0/1/0/0 |

<a id="t_st_lab_microbio_c_perfringens_nd"></a>
#### t_st_lab_microbio_c_perfringens_nd

Rows: **137** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | cpfgn_colony_count_1 | float | Y |  |  |
| 10 | cpfgn_colony_count_2 | float | Y |  |  |
| 11 | cpfgn_dilution | float | Y |  |  |
| 12 | cpfgn_interprete_value | nvarchar(20) | Y |  |  |
| 13 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 14 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_c_perfringens_nd | CLUSTERED | PK | microbio_lab_id |  | 0/1/0/0 |

<a id="t_st_lab_microbio_coliform_cfu"></a>
#### t_st_lab_microbio_coliform_cfu

Rows: **3** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | clfc_colony_count_1 | float | Y |  |  |
| 10 | clfc_colony_count_2 | float | Y |  |  |
| 11 | clfc_dilution | float | Y |  |  |
| 12 | clfc_calculate_value | float | Y |  |  |
| 13 | clfc_interprete_value | nvarchar(20) | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 15 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_coliform_cfu | CLUSTERED | PK | microbio_lab_id |  | 0/1/0/0 |

<a id="t_st_lab_microbio_coliform_mpn"></a>
#### t_st_lab_microbio_coliform_mpn

Rows: **1** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | clfm_positive_tube_1 | float | Y |  |  |
| 10 | clfm_positive_tube_2 | float | Y |  |  |
| 11 | clfm_positive_tube_3 | float | Y |  |  |
| 12 | clfm_interprete_value | nvarchar(20) | Y |  |  |
| 13 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 14 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_coliform_mpn | CLUSTERED | PK | microbio_lab_id |  | 0/1/0/0 |

<a id="t_st_lab_microbio_ecoli_cfu"></a>
#### t_st_lab_microbio_ecoli_cfu

Rows: **0** · Size: 0 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | eclc_colony_count_1 | float | Y |  |  |
| 10 | eclc_colony_count_2 | float | Y |  |  |
| 11 | eclc_dilution | float | Y |  |  |
| 12 | eclc_calculate_value | float | Y |  |  |
| 13 | eclc_interprete_value | nvarchar(20) | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 15 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_ecoli_cfu | CLUSTERED | PK | microbio_lab_id |  | 0/1/0/0 |

<a id="t_st_lab_microbio_ecoli_mpn"></a>
#### t_st_lab_microbio_ecoli_mpn

Rows: **212** · Size: 136 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | eclm_positive_tube_1 | float | Y |  |  |
| 10 | eclm_positive_tube_2 | float | Y |  |  |
| 11 | eclm_positive_tube_3 | float | Y |  |  |
| 12 | eclm_interprete_value | nvarchar(20) | Y |  |  |
| 13 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 14 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_ecoli_mpn | CLUSTERED | PK | microbio_lab_id |  | 0/1/0/0 |

<a id="t_st_lab_microbio_mpn_standard"></a>
#### t_st_lab_microbio_mpn_standard

Rows: **64** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | mpn_id | uniqueidentifier | N | PK |  |
| 2 | pt1 | float | N |  |  |
| 3 | pt2 | float | N |  |  |
| 4 | pt3 | float | N |  |  |
| 5 | mpn | nvarchar(10) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_mpn_standard | CLUSTERED | PK | mpn_id |  | 0/0/0/0 |

<a id="t_st_lab_microbio_s_aureus_cfu"></a>
#### t_st_lab_microbio_s_aureus_cfu

Rows: **212** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | sac_colony_count_1 | float | Y |  |  |
| 10 | sac_colony_count_2 | float | Y |  |  |
| 11 | sac_dilution | float | Y |  |  |
| 12 | sac_calculate_value | float | Y |  |  |
| 13 | sac_interprete_value | nvarchar(20) | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 15 | sac_volume | float | Y |  |  |
| 16 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_s_aureus_cfu | CLUSTERED | PK | microbio_lab_id |  | 0/1/0/0 |

<a id="t_st_lab_microbio_s_aureus_nd"></a>
#### t_st_lab_microbio_s_aureus_nd

Rows: **0** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | san_colony_count_1 | float | Y |  |  |
| 10 | san_colony_count_2 | float | Y |  |  |
| 11 | san_dilution | float | Y |  |  |
| 12 | san_interprete_value | nvarchar(20) | Y |  |  |
| 13 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 14 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_s_aureus_nd | CLUSTERED | PK | microbio_lab_id |  | 0/1/0/0 |

<a id="t_st_lab_microbio_salmonella"></a>
#### t_st_lab_microbio_salmonella

Rows: **218** · Size: 136 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | smnl_interprete_value | nvarchar(20) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 11 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_salmonella | CLUSTERED | PK | microbio_lab_id |  | 0/1/0/0 |

<a id="t_st_lab_microbio_tpc"></a>
#### t_st_lab_microbio_tpc

Rows: **212** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | tpc_colony_count_1 | float | Y |  |  |
| 10 | tpc_colony_count_2 | float | Y |  |  |
| 11 | tpc_dilution | float | Y |  |  |
| 12 | tpc_calculate_value | float | Y |  |  |
| 13 | tpc_interprete_value | nvarchar(20) | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 15 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_tpc | CLUSTERED | PK | microbio_lab_id |  | 0/2/0/0 |

<a id="t_st_lab_microbio_yeast_mold"></a>
#### t_st_lab_microbio_yeast_mold

Rows: **213** · Size: 136 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | ym_colony_count_1 | float | Y |  |  |
| 10 | ym_colony_count_2 | float | Y |  |  |
| 11 | ym_dilution | float | Y |  |  |
| 12 | ym_calculate_value | float | Y |  |  |
| 13 | ym_interprete_value | nvarchar(20) | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 15 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_microbio_mold | CLUSTERED | PK | microbio_lab_id |  | 0/1/0/0 |

<a id="t_st_lab_sensory"></a>
#### t_st_lab_sensory

Rows: **154** · Size: 136 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | inspection_appearance_dry | float | Y |  |  |
| 10 | inspection_appearance_moist | float | Y |  |  |
| 11 | inspection_color_weaker | float | Y |  |  |
| 12 | inspection_color_darker | float | Y |  |  |
| 13 | inspection_odour_weaker | float | Y |  |  |
| 14 | inspection_odour_darker | float | Y |  |  |
| 15 | inspection_taste_weaker | float | Y |  |  |
| 16 | inspection_taste_darker | float | Y |  |  |
| 17 | solution_appearance_liquid | float | Y |  |  |
| 18 | solution_appearance_concentrated | float | Y |  |  |
| 19 | solution_color_weaker | float | Y |  |  |
| 20 | solution_color_darker | float | Y |  |  |
| 21 | solution_odour_weaker | float | Y |  |  |
| 22 | solution_odour_darker | float | Y |  |  |
| 23 | solution_taste_weaker | float | Y |  |  |
| 24 | solution_taste_darker | float | Y |  |  |
| 25 | is_repeat | bit | Y |  | DEFAULT ((0)) |
| 26 | recheck_round | int | Y |  | DEFAULT ((0)) |
| 27 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 28 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_sensory | CLUSTERED | PK | sensory_lab_id |  | 0/4/0/0 |

<a id="t_st_lab_sensory_color_a"></a>
#### t_st_lab_sensory_color_a

Rows: **19** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | color_a_value_1 | float | Y |  |  |
| 10 | color_a_value_2 | float | Y |  |  |
| 11 | color_a_value_avg | float | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 13 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_sensory_color_a | CLUSTERED | PK | sensory_lab_id |  | 0/0/0/0 |

<a id="t_st_lab_sensory_color_b"></a>
#### t_st_lab_sensory_color_b

Rows: **16** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | color_b_value_1 | float | Y |  |  |
| 10 | color_b_value_2 | float | Y |  |  |
| 11 | color_b_value_avg | float | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 13 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_sensory_color_b | CLUSTERED | PK | sensory_lab_id |  | 0/0/0/0 |

<a id="t_st_lab_sensory_color_l"></a>
#### t_st_lab_sensory_color_l

Rows: **19** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | sensory_lab_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | Y |  |  |
| 3 | sample_code | nvarchar(50) | Y |  |  |
| 4 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 5 | receive_date | date | Y |  |  |
| 6 | test_by | nvarchar(50) | Y |  |  |
| 7 | test_date | datetime | Y |  |  |
| 8 | remark | nvarchar(500) | Y |  |  |
| 9 | color_l_value_1 | float | Y |  |  |
| 10 | color_l_value_2 | float | Y |  |  |
| 11 | color_l_value_avg | float | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 13 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_lab_sensory_color_l | CLUSTERED | PK | sensory_lab_id |  | 0/0/0/0 |

### Module: Special Test - request / workflow / master

<a id="t_st_analysis_method"></a>
#### t_st_analysis_method

Rows: **101** · Size: 72 KB · Created: 2025-05-27 13:15:28 · Modified: 2025-05-27 13:15:30

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | analysis_method_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | test_item_no | nvarchar(50) | Y |  |  |
| 3 | test_item_name | nvarchar(100) | Y |  |  |
| 4 | test_method_name | nvarchar(300) | Y |  |  |
| 5 | analysis_group | nvarchar(50) | Y |  |  |
| 6 | analysis_lab | nvarchar(50) | Y |  |  |
| 7 | remark | nvarchar(255) | Y |  |  |
| 8 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 9 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 10 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 11 | update_by | nvarchar(25) | Y |  |  |
| 12 | update_date | datetime | Y |  |  |
| 13 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 14 | test_unit | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_analysis_method | CLUSTERED | PK | analysis_method_id |  | 148/99/0/2 |

Referenced by: `t_st_manage_method_item`(analysis_method_id), `t_st_qaqc_analysis_test`(analysis_method_id)

<a id="t_st_building"></a>
#### t_st_building

Rows: **14** · Size: 72 KB · Created: 2025-07-15 09:55:26 · Modified: 2025-07-15 11:13:15

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | building_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | building_code | nvarchar(50) | N |  |  |
| 3 | building_name | nvarchar(250) | Y |  |  |
| 4 | building_description | nvarchar(250) | Y |  |  |
| 5 | building_group | nvarchar(50) | Y |  |  |
| 6 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 7 | create_by | nvarchar(25) | N |  | DEFAULT (N'system'); User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_building | CLUSTERED | PK | building_id |  | 0/32/0/2 |

<a id="t_st_building_user"></a>
#### t_st_building_user

Rows: **175** · Size: 72 KB · Created: 2025-07-15 09:57:02 · Modified: 2025-07-15 09:57:02

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | building_user_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | building_code | nvarchar(50) | N |  |  |
| 3 | user_id | nvarchar(50) | N |  |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_building_user | CLUSTERED | PK | building_user_id |  | 0/94/0/4 |

<a id="t_st_com_combobox_item"></a>
#### t_st_com_combobox_item

Rows: **171** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | combobox_item_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | group_name | varchar(50) | N |  |  |
| 3 | value_member | nvarchar(100) | N |  |  |
| 4 | display_member | nvarchar(100) | N |  |  |
| 5 | description | nvarchar(255) | Y |  |  |
| 6 | display_sequence | int | Y |  |  |
| 7 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 8 | create_by | nvarchar(25) | N |  | DEFAULT (N'System') |
| 9 | create_datetime | datetime | N |  | DEFAULT (getdate()) |
| 10 | update_by | nvarchar(25) | Y |  |  |
| 11 | update_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | N |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_com_combobox_item | CLUSTERED | PK | combobox_item_id |  | 0/435/0/6 |

<a id="t_st_item"></a>
#### t_st_item

Rows: **1** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_master_id | uniqueidentifier | N | PK |  |
| 2 | item_number | varchar(50) | Y |  |  |
| 3 | item_description | varchar(500) | Y |  |  |
| 4 | remark | varchar(500) | Y |  |  |
| 5 | is_active | nchar(3) | Y |  |  |
| 6 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 7 | create_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_item | CLUSTERED | PK | item_master_id |  | 29/57/0/0 |

Referenced by: `t_st_manage_method_item`(item_master_id)

<a id="t_st_manage_method_item"></a>
#### t_st_manage_method_item

Rows: **3** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-08-28 09:57:29

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | manage_method_item_id | uniqueidentifier | N | PK FK→t_st_manage_method_item.manage_method_item_id | DEFAULT (newid()) |
| 2 | item_master_id | uniqueidentifier | N | FK→t_st_item.item_master_id | DEFAULT (newid()) |
| 3 | analysis_method_id | uniqueidentifier | N | FK→t_st_analysis_method.analysis_method_id | DEFAULT (newid()) |
| 4 | prefix_limit_id | uniqueidentifier | N | FK→t_lims_prefix_limit.prefix_limit_id | DEFAULT (newid()) |
| 5 | frequency_type | nvarchar(100) | Y |  |  |
| 6 | standard_result | nvarchar(50) | Y |  |  |
| 7 | standard_result_between | nvarchar(50) | Y |  |  |
| 8 | test_unit | nvarchar(50) | Y |  |  |
| 9 | test_days | int | N |  |  |
| 10 | chemical_lab | nvarchar(50) | Y |  |  |
| 11 | microbio_lab | nvarchar(50) | Y |  |  |
| 12 | remark | nvarchar(500) | Y |  |  |
| 13 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 14 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 15 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 16 | update_by | nvarchar(25) | Y |  |  |
| 17 | update_date | datetime | Y |  |  |
| 18 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_manage_method_item | CLUSTERED | PK | manage_method_item_id |  | 7/15/0/0 |

Referenced by: `t_st_manage_method_item`(manage_method_item_id), `t_st_sw_lab_chemical_bod`(manage_method_item_id), `t_st_sw_lab_chemical_cod`(manage_method_item_id), `t_st_sw_lab_chemical_ds`(manage_method_item_id), `t_st_sw_lab_chemical_ntg`(manage_method_item_id), `t_st_sw_lab_chemical_oil`(manage_method_item_id), `t_st_sw_lab_chemical_ph`(manage_method_item_id), `t_st_sw_lab_chemical_ss`(manage_method_item_id), `t_st_sw_lab_microbio_bacillus`(manage_method_item_id), `t_st_sw_lab_microbio_clostridium_water`(manage_method_item_id), `t_st_sw_lab_microbio_clostridium`(manage_method_item_id), `t_st_sw_lab_microbio_coliform_hand`(manage_method_item_id), `t_st_sw_lab_microbio_coliform_mpn`(manage_method_item_id), `t_st_sw_lab_microbio_coliform`(manage_method_item_id), `t_st_sw_lab_microbio_ecoli_hand`(manage_method_item_id), `t_st_sw_lab_microbio_ecoli_mpn`(manage_method_item_id), `t_st_sw_lab_microbio_ecoli`(manage_method_item_id), `t_st_sw_lab_microbio_residue`(manage_method_item_id), `t_st_sw_lab_microbio_salmonella_hand`(manage_method_item_id), `t_st_sw_lab_microbio_salmonella_water`(manage_method_item_id), `t_st_sw_lab_microbio_salmonella`(manage_method_item_id), `t_st_sw_lab_microbio_stap_hand`(manage_method_item_id), `t_st_sw_lab_microbio_stap_nd`(manage_method_item_id), `t_st_sw_lab_microbio_stap`(manage_method_item_id), `t_st_sw_lab_microbio_tpc_air`(manage_method_item_id), `t_st_sw_lab_microbio_tpc_hand`(manage_method_item_id), `t_st_sw_lab_microbio_tpc_water`(manage_method_item_id), `t_st_sw_lab_microbio_tpc`(manage_method_item_id), `t_st_sw_lab_microbio_yeast_mold_air`(manage_method_item_id), `t_st_sw_lab_microbio_yeast_mold`(manage_method_item_id)

<a id="t_st_qaqc_analysis_test"></a>
#### t_st_qaqc_analysis_test

Rows: **2,502** · Size: 1,224 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-27 13:15:30

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | analysis_test_special_test_id | uniqueidentifier | N | PK |  |
| 2 | qaqc_scan_special_test_id | uniqueidentifier | N |  |  |
| 3 | analysis_method_id | uniqueidentifier | N | FK→t_st_analysis_method.analysis_method_id | DEFAULT (newid()) |
| 4 | manage_method_item_id | uniqueidentifier | Y |  | DEFAULT (newid()) |
| 5 | result | nvarchar(50) | Y |  |  |
| 6 | result_between | nvarchar(50) | Y |  |  |
| 7 | remark | nvarchar(500) | Y |  |  |
| 8 | create_by | nvarchar(25) | N |  |  |
| 9 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 10 | update_by | nvarchar(25) | Y |  |  |
| 11 | update_date | datetime | Y |  |  |
| 12 | ref_analysis_test_fg_id | uniqueidentifier | Y |  |  |
| 13 | is_tester_submit | bit | Y |  |  |
| 14 | is_tester_submit_by | nvarchar(50) | Y |  |  |
| 15 | is_tester_submit_date | datetime | Y |  |  |
| 16 | is_reviewer_submit | bit | Y |  |  |
| 17 | is_reviewer_submit_by | nvarchar(50) | Y |  |  |
| 18 | is_reviewer_submit_date | datetime | Y |  |  |
| 19 | is_supervisor_submit | bit | Y |  |  |
| 20 | is_supervisor_submit_by | nvarchar(50) | Y |  |  |
| 21 | is_supervisor_submit_date | datetime | Y |  |  |
| 22 | is_tester_submit_remark | varchar(500) | Y |  |  |
| 23 | is_reviewer_submit_remark | varchar(500) | Y |  |  |
| 24 | is_supervisor_submit_remark | varchar(500) | Y |  |  |
| 25 | is_supervisor_submit_status | nvarchar(50) | Y |  |  |
| 26 | standard_result | nvarchar(50) | Y |  |  |
| 27 | standard_result_between | nvarchar(50) | Y |  |  |
| 28 | prefix_limit | nvarchar(50) | Y |  |  |
| 29 | frequency_type | nvarchar(100) | Y |  |  |
| 30 | test_unit | nvarchar(50) | Y |  |  |
| 31 | rowversion | timestamp | Y |  |  |
| 32 | is_manager_submit | bit | Y |  |  |
| 33 | is_manager_submit_remark | varchar(500) | Y |  |  |
| 34 | is_manager_submit_status | nvarchar(50) | Y |  |  |
| 35 | is_manager_submit_by | nvarchar(50) | Y |  |  |
| 36 | is_manager_submit_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_qaqc_analysis_test | CLUSTERED | PK | analysis_test_special_test_id |  | 9/260/0/6 |

<a id="t_st_qaqc_analysis_transaction"></a>
#### t_st_qaqc_analysis_transaction

Rows: **5,477** · Size: 1,224 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | log_type | nvarchar(25) | Y |  |  |
| 3 | qaqc_scan_special_test_id | uniqueidentifier | N |  |  |
| 4 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 5 | result | nvarchar(50) | Y |  |  |
| 6 | result_between | nvarchar(50) | Y |  |  |
| 7 | receive_date | datetime | Y |  |  |
| 8 | transation_by | nvarchar(50) | Y |  |  |
| 9 | transaction_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_qaqc_analysis_transaction | CLUSTERED | PK | tran_id |  | 2/0/0/2 |

<a id="t_st_qaqc_scan"></a>
#### t_st_qaqc_scan

Rows: **776** · Size: 456 KB · Created: 2025-08-06 14:55:43 · Modified: 2026-09-23 13:23:00

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | qaqc_scan_special_test_id | uniqueidentifier | N | PK |  |
| 2 | special_test_receive_id | uniqueidentifier | N |  | DEFAULT (newid()) |
| 3 | sample_code | nvarchar(20) | Y |  |  |
| 4 | sample_name | nvarchar(50) | Y |  |  |
| 5 | quantity | nvarchar(25) | Y |  |  |
| 6 | amount | nvarchar(100) | Y |  |  |
| 7 | uom | nvarchar(25) | Y |  |  |
| 8 | lims_scaned | nvarchar(500) | Y |  |  |
| 9 | qc_center_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 10 | qc_center_scan_by | nvarchar(50) | Y |  |  |
| 11 | qc_center_scan_date | datetime | Y |  |  |
| 12 | qc_center_scan_remark | nvarchar(500) | Y |  |  |
| 13 | microbio_plate_no | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_qaqc_scan | CLUSTERED | PK | qaqc_scan_special_test_id |  | 20/169/0/1 |

Referenced by: `t_st_sw_lab_chemical_bod`(qaqc_scan_special_test_id), `t_st_sw_lab_chemical_cod`(qaqc_scan_special_test_id), `t_st_sw_lab_chemical_ds`(qaqc_scan_special_test_id), `t_st_sw_lab_chemical_ntg`(qaqc_scan_special_test_id), `t_st_sw_lab_chemical_oil`(qaqc_scan_special_test_id), `t_st_sw_lab_chemical_ph`(qaqc_scan_special_test_id), `t_st_sw_lab_chemical_ss`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_bacillus`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_clostridium_water`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_clostridium`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_coliform_hand`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_coliform_mpn`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_coliform`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_ecoli_hand`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_ecoli_mpn`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_ecoli`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_residue`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_salmonella_hand`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_salmonella_water`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_salmonella`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_stap_hand`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_stap_nd`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_stap`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_tpc_air`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_tpc_hand`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_tpc_water`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_tpc`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_yeast_mold_air`(qaqc_scan_special_test_id), `t_st_sw_lab_microbio_yeast_mold`(qaqc_scan_special_test_id)

<a id="t_st_request_detail"></a>
#### t_st_request_detail

Rows: **168** · Size: 136 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | special_request_detail_id | uniqueidentifier | N | PK |  |
| 2 | special_request_header_id | uniqueidentifier | N |  |  |
| 3 | sample_container | nvarchar(50) | Y |  |  |
| 4 | sample_description | nvarchar(50) | Y |  |  |
| 5 | sample_temperature | nvarchar(50) | Y |  |  |
| 6 | analysis_report_type | nvarchar(50) | Y |  |  |
| 7 | analysis_report_date | date | Y |  |  |
| 8 | receipt_report_type | nvarchar(50) | Y |  |  |
| 9 | receipt_report_reason | nvarchar(100) | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 12 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 13 | update_by | nvarchar(25) | Y |  |  |
| 14 | update_date | datetime | Y |  |  |
| 15 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 16 | is_edx | bit | Y |  |  |
| 17 | is_ftir | bit | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_request_detail | CLUSTERED | PK | special_request_detail_id |  | 4/261/0/5 |

<a id="t_st_request_detail_information"></a>
#### t_st_request_detail_information

Rows: **0** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | special_request_detail_information_id | uniqueidentifier | N | PK |  |
| 2 | special_request_detail_id | uniqueidentifier | N |  |  |
| 3 | information_name | nvarchar(200) | Y |  |  |
| 4 | sub_information | nvarchar(200) | Y |  |  |
| 5 | is_repeat | bit | Y |  |  |
| 6 | repeat_round | int | Y |  |  |
| 7 | is_require_spec | bit | Y |  |  |
| 8 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 9 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_request_detail_information | CLUSTERED | PK | special_request_detail_information_id |  | 0/4/0/0 |

<a id="t_st_request_detail_objective"></a>
#### t_st_request_detail_objective

Rows: **168** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | special_request_detail_objective_id | uniqueidentifier | N | PK |  |
| 2 | special_request_detail_id | uniqueidentifier | N |  |  |
| 3 | objective_name | nvarchar(200) | Y |  |  |
| 4 | sub_objective | nvarchar(200) | Y |  |  |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_request_detail_objective | CLUSTERED | PK | special_request_detail_objective_id |  | 0/73/0/4 |

<a id="t_st_request_header"></a>
#### t_st_request_header

Rows: **172** · Size: 200 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | special_request_header_id | uniqueidentifier | N | PK |  |
| 2 | special_request_number | nvarchar(50) | Y |  |  |
| 3 | applicant | nvarchar(25) | Y |  |  |
| 4 | factory | nvarchar(25) | Y |  |  |
| 5 | division | nvarchar(25) | Y |  |  |
| 6 | position | nvarchar(25) | Y |  |  |
| 7 | telephone | nvarchar(25) | Y |  |  |
| 8 | fax | nvarchar(25) | Y |  |  |
| 9 | mobile | nvarchar(25) | Y |  |  |
| 10 | line_id | nvarchar(25) | Y |  |  |
| 11 | email | nvarchar(50) | Y |  |  |
| 12 | remark | nvarchar(500) | Y |  |  |
| 13 | sent_by | nvarchar(25) | Y |  |  |
| 14 | sent_date | datetime | Y |  |  |
| 15 | sent_telephone | nvarchar(25) | Y |  |  |
| 16 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 17 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 18 | update_by | nvarchar(25) | Y |  |  |
| 19 | update_date | datetime | Y |  |  |
| 20 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 21 | submit_status | nvarchar(20) | Y |  |  |
| 22 | submit_by | nvarchar(25) | Y |  |  |
| 23 | submit_date | datetime | Y |  |  |
| 24 | approve_status | nvarchar(20) | Y |  |  |
| 25 | approve_by | nvarchar(25) | Y |  |  |
| 26 | approve_date | datetime | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_request_header | CLUSTERED | PK | special_request_header_id |  | 147/124/0/10 |

<a id="t_st_request_method"></a>
#### t_st_request_method

Rows: **739** · Size: 328 KB · Created: 2025-11-18 11:41:02 · Modified: 2025-11-18 11:41:03

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | special_request_method_id | uniqueidentifier | N | PK |  |
| 2 | special_request_header_id | uniqueidentifier | N |  |  |
| 3 | analysis_method_id | uniqueidentifier | Y |  | DEFAULT (newid()) |
| 4 | analysis_group | nvarchar(50) | Y |  |  |
| 5 | test_item_name | nvarchar(100) | Y |  |  |
| 6 | test_method_name | nvarchar(300) | Y |  |  |
| 7 | remark | nvarchar(500) | Y |  |  |
| 8 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 9 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 10 | update_by | nvarchar(25) | Y |  |  |
| 11 | update_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 13 | parameter | nvarchar(100) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_request_method | CLUSTERED | PK | special_request_method_id |  | 4/8/0/5 |

<a id="t_st_request_sample_item"></a>
#### t_st_request_sample_item

Rows: **950** · Size: 392 KB · Created: 2025-11-11 14:34:13 · Modified: 2026-09-22 09:42:42

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | special_request_sample_id | uniqueidentifier | N | PK |  |
| 2 | special_request_header_id | uniqueidentifier | N |  |  |
| 3 | sample_name | nvarchar(50) | Y |  |  |
| 4 | item_master_id | uniqueidentifier | Y |  |  |
| 5 | item_number | varchar(50) | Y |  |  |
| 6 | quantity | nvarchar(25) | Y |  |  |
| 7 | amount | nvarchar(100) | Y |  |  |
| 8 | uom | nvarchar(25) | Y |  |  |
| 9 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 10 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 11 | update_by | nvarchar(25) | Y |  |  |
| 12 | update_date | datetime | Y |  |  |
| 13 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_request_sample_item | CLUSTERED | PK | special_request_sample_id |  | 54/12/0/51 |

<a id="t_st_running_item"></a>
#### t_st_running_item

Rows: **1** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_st_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | running_number | int | Y |  |  |
| 3 | digit | int | Y |  |  |
| 4 | prefix | nvarchar(3) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_running_item | CLUSTERED | PK | running_st_id |  | 0/0/0/0 |

<a id="t_st_running_special_test"></a>
#### t_st_running_special_test

Rows: **2** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | year | varchar(4) | N |  |  |
| 3 | month | nvarchar(2) | N |  |  |
| 4 | day | nvarchar(2) | N |  |  |
| 5 | running | int | N |  |  |
| 6 | prefix | nvarchar(5) | Y |  |  |
| 7 | sufix | nvarchar(5) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_running_special_test | CLUSTERED | PK | running_id |  | 5/6/0/6 |

<a id="t_st_special_test_receive"></a>
#### t_st_special_test_receive

Rows: **882** · Size: 584 KB · Created: 2025-08-06 14:54:56 · Modified: 2026-09-23 11:09:12

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | special_test_receive_id | uniqueidentifier | N | PK |  |
| 2 | special_request_header_id | uniqueidentifier | N |  |  |
| 3 | special_request_sample_id | uniqueidentifier | N |  |  |
| 4 | requisition_no | nvarchar(50) | Y |  |  |
| 5 | sample_container | nvarchar(50) | Y |  |  |
| 6 | sample_temperature | nvarchar(50) | Y |  |  |
| 7 | analysis_report_type | nvarchar(50) | Y |  |  |
| 8 | analysis_report_date | date | Y |  |  |
| 9 | sample_code | nvarchar(20) | Y |  |  |
| 10 | sample_name | nvarchar(50) | Y |  |  |
| 11 | quantity | nvarchar(25) | Y |  |  |
| 12 | amount | nvarchar(100) | Y |  |  |
| 13 | uom | nvarchar(25) | Y |  |  |
| 14 | approve_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 15 | approve_by | nvarchar(50) | Y |  |  |
| 16 | approve_date | datetime | Y |  |  |
| 17 | approve_remark | nvarchar(500) | Y |  |  |
| 18 | is_qr_print | bit | Y |  |  |
| 19 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 20 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 21 | update_by | nvarchar(25) | Y |  |  |
| 22 | update_date | datetime | Y |  |  |
| 23 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 24 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 25 | supervisor_submit_date | datetime | Y |  |  |
| 26 | supervisor_submit_remark | nvarchar(500) | Y |  |  |
| 27 | qc_manager_status | nvarchar(25) | Y |  |  |
| 28 | qc_manager_by | nvarchar(25) | Y |  |  |
| 29 | qc_manager_date | datetime | Y |  |  |
| 30 | qc_manager_remark | nvarchar(500) | Y |  |  |
| 31 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_special_test_receive | CLUSTERED | PK | special_test_receive_id |  | 113/148/0/4 |

<a id="t_st_transaction"></a>
#### t_st_transaction

Rows: **10,562** · Size: 5,256 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | transaction_type | nvarchar(50) | Y |  |  |
| 3 | log_type | nvarchar(50) | Y |  |  |
| 4 | special_request_header_id | uniqueidentifier | N |  |  |
| 5 | special_request_sample_id | uniqueidentifier | N |  |  |
| 6 | requisition_no | nvarchar(50) | Y |  |  |
| 7 | sample_code | nvarchar(20) | Y |  |  |
| 8 | sample_name | nvarchar(50) | Y |  |  |
| 9 | quantity | float | Y |  |  |
| 10 | uom | nvarchar(25) | Y |  |  |
| 11 | status | nvarchar(50) | Y |  | DEFAULT ('OPEN') |
| 12 | status_submit | nvarchar(50) | Y |  |  |
| 13 | submit_by | nvarchar(50) | Y |  |  |
| 14 | submit_date | datetime | Y |  |  |
| 15 | transation_by | nvarchar(50) | Y |  |  |
| 16 | transaction_date | datetime | Y |  |  |
| 17 | remark_qaqc | nvarchar(100) | Y |  |  |
| 18 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_transaction | CLUSTERED | PK | tran_id |  | 5/0/0/5 |

<a id="t_st_uom"></a>
#### t_st_uom

Rows: **4** · Size: 72 KB · Created: 2025-05-13 14:52:19 · Modified: 2025-05-13 14:52:19

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | uom_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | uom | nvarchar(50) | Y |  |  |
| 3 | description | nvarchar(200) | Y |  | Description. |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM'); User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_st_uom | CLUSTERED | PK | uom_id |  | 0/68/0/0 |

### Module: Swab & Waste-water - lab results

<a id="t_sw_lab_chemical_bod"></a>
#### t_sw_lab_chemical_bod

Rows: **108** · Size: 200 KB · Created: 2024-07-01 14:55:52 · Modified: 2026-04-07 15:27:08

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | waste_water_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_waste_water_qaqc_scan.waste_water_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 11 | bod_sample_volume | float | Y |  |  |
| 12 | bod_dilution | float | Y |  |  |
| 13 | bod_do_meter_no | float | Y |  |  |
| 14 | bod_incubator_no | float | Y |  |  |
| 15 | bod_standard_bottle_in | datetime | Y |  |  |
| 16 | bod_standard_bottle_out | datetime | Y |  |  |
| 17 | bod_standard_bottle_no | float | Y |  |  |
| 18 | bod_standard_volume | float | Y |  |  |
| 19 | bod_standard_dilution | float | Y |  |  |
| 20 | bod_standard_do0_value | float | Y |  |  |
| 21 | bod_standard_do0_temp | float | Y |  |  |
| 22 | bod_standard_do5_value | float | Y |  |  |
| 23 | bod_standard_do5_temp | float | Y |  |  |
| 24 | bod_standard_do_diff | float | Y |  |  |
| 25 | bod_standard_calculate_value | float | Y |  |  |
| 26 | bod_sample_bottle_no | float | Y |  |  |
| 27 | bod_sample_do0_value | float | Y |  |  |
| 28 | bod_sample_do0_temp | float | Y |  |  |
| 29 | bod_sample_do5_value | float | Y |  |  |
| 30 | bod_sample_do5_temp | float | Y |  |  |
| 31 | bod_sample_do_diff | float | Y |  |  |
| 32 | bod_sample_calculate_value | float | Y |  |  |
| 33 | bod_blank_bottle_no | float | Y |  |  |
| 34 | bod_blank_volume | float | Y |  |  |
| 35 | bod_blank_dilution | float | Y |  |  |
| 36 | bod_blank_do0_value | float | Y |  |  |
| 37 | bod_blank_do0_temp | float | Y |  |  |
| 38 | bod_blank_do5_value | float | Y |  |  |
| 39 | bod_blank_do5_temp | float | Y |  |  |
| 40 | bod_blank_do_diff | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_chemical_bod | CLUSTERED | PK | chemical_lab_id |  | 0/1/0/0 |

<a id="t_sw_lab_chemical_cod"></a>
#### t_sw_lab_chemical_cod

Rows: **254** · Size: 264 KB · Created: 2024-07-01 14:55:52 · Modified: 2026-04-07 15:27:08

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | waste_water_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_waste_water_qaqc_scan.waste_water_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 11 | cod_sample_volume | float | Y |  |  |
| 12 | cod_dilution | float | Y |  |  |
| 13 | cod_curve_0 | float | Y |  |  |
| 14 | cod_curve_15 | float | Y |  |  |
| 15 | cod_curve_30 | float | Y |  |  |
| 16 | cod_curve_45 | float | Y |  |  |
| 17 | cod_curve_60 | float | Y |  |  |
| 18 | cod_curve_90 | float | Y |  |  |
| 19 | cod_curve_r2 | float | Y |  |  |
| 20 | cod_standard_volume | float | Y |  |  |
| 21 | cod_standard_dilution | float | Y |  |  |
| 22 | cod_standard_ml_tested | float | Y |  |  |
| 23 | cod_standard_1 | float | Y |  |  |
| 24 | cod_standard_2 | float | Y |  |  |
| 25 | cod_standard_3 | float | Y |  |  |
| 26 | cod_standard_avg | float | Y |  |  |
| 27 | cod_sample_ml_tested | float | Y |  |  |
| 28 | cod_tube1_1 | float | Y |  |  |
| 29 | cod_tube1_2 | float | Y |  |  |
| 30 | cod_tube1_3 | float | Y |  |  |
| 31 | cod_tube1_avg | float | Y |  |  |
| 32 | cod_tube2_1 | float | Y |  |  |
| 33 | cod_tube2_2 | float | Y |  |  |
| 34 | cod_tube2_3 | float | Y |  |  |
| 35 | cod_tube2_avg | float | Y |  |  |
| 36 | cod_tube_avg | float | Y |  |  |
| 37 | cod_calculate_value | float | Y |  |  |
| 38 | cod_percent_value | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_chemical_cod | CLUSTERED | PK | chemical_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_chemical_ds"></a>
#### t_sw_lab_chemical_ds

Rows: **107** · Size: 200 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | waste_water_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_waste_water_qaqc_scan.waste_water_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 11 | ds_sample | float | Y |  |  |
| 12 | ds_no1_crusible_no | float | Y |  |  |
| 13 | ds_no1_crusible_weight | float | Y |  |  |
| 14 | ds_no1_crusible_sample_weight | float | Y |  |  |
| 15 | ds_no1_ppm_value | float | Y |  |  |
| 16 | ds_no2_crusible_no | float | Y |  |  |
| 17 | ds_no2_crusible_weight | float | Y |  |  |
| 18 | ds_no2_crusible_sample_weight | float | Y |  |  |
| 19 | ds_no2_ppm_value | float | Y |  |  |
| 20 | ds_ppm_avg | float | Y |  |  |
| 21 | ds_final_result | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_chemical_ds | CLUSTERED | PK | chemical_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_chemical_ntg"></a>
#### t_sw_lab_chemical_ntg

Rows: **109** · Size: 72 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | waste_water_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_waste_water_qaqc_scan.waste_water_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 11 | ntg_machine_name | nvarchar(50) | Y |  |  |
| 12 | ntg_sample | float | Y |  |  |
| 13 | ntg_concentration | float | Y |  |  |
| 14 | ntg_blank | float | Y |  |  |
| 15 | ntg_h2so4 | float | Y |  |  |
| 16 | ntg_ppm_value | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_chemical_ntg | CLUSTERED | PK | chemical_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_chemical_oil"></a>
#### t_sw_lab_chemical_oil

Rows: **451** · Size: 264 KB · Created: 2024-07-01 14:55:52 · Modified: 2026-04-07 15:27:08

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | waste_water_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_waste_water_qaqc_scan.waste_water_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 11 | oil_analyzer_no | nchar(10) | Y |  |  |
| 12 | oil_standard_value | float | Y |  |  |
| 13 | oil_standard_ppm_value | float | Y |  |  |
| 14 | oil_sample_volume | float | Y |  |  |
| 15 | oil_dilution | float | Y |  |  |
| 16 | oil_sample_value | float | Y |  |  |
| 17 | oil_sample_ppm_value | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_chemical_oil | CLUSTERED | PK | chemical_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_chemical_ph"></a>
#### t_sw_lab_chemical_ph

Rows: **451** · Size: 264 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | waste_water_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_waste_water_qaqc_scan.waste_water_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 11 | ph_meter_number | nvarchar(20) | Y |  |  |
| 12 | ph_value | float | Y |  |  |
| 13 | ph_temp | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_chemical_ph | CLUSTERED | PK | chemical_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_chemical_ss"></a>
#### t_sw_lab_chemical_ss

Rows: **107** · Size: 200 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | chemical_lab_id | uniqueidentifier | N | PK |  |
| 2 | waste_water_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_waste_water_qaqc_scan.waste_water_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 11 | ss_sample | float | Y |  |  |
| 12 | ss_no1_paper_no | float | Y |  |  |
| 13 | ss_no1_paper_weight | float | Y |  |  |
| 14 | ss_no1_paper_sample_weight | float | Y |  |  |
| 15 | ss_no1_ppm_value | float | Y |  |  |
| 16 | ss_no2_paper_no | float | Y |  |  |
| 17 | ss_no2_paper_weight | float | Y |  |  |
| 18 | ss_no2_paper_sample_weight | float | Y |  |  |
| 19 | ss_no2_ppm_value | float | Y |  |  |
| 20 | ss_ppm_avg | float | Y |  |  |
| 21 | ss_final_result | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_chemical_ss | CLUSTERED | PK | chemical_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_bacillus"></a>
#### t_sw_lab_microbio_bacillus

Rows: **1,497** · Size: 712 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | bcl_myp_colony_count_1 | float | Y |  |  |
| 11 | bcl_myp_colony_count_2 | float | Y |  |  |
| 12 | bcl_myp_use_colony_count_1 | float | Y |  |  |
| 13 | bcl_myp_use_colony_count_2 | float | Y |  |  |
| 14 | bcl_tsba_colony_count_1 | float | Y |  |  |
| 15 | bcl_tsba_colony_count_2 | float | Y |  |  |
| 16 | bcl_calculate_value_1 | float | Y |  |  |
| 17 | bcl_calculate_value_2 | float | Y |  |  |
| 18 | bcl_volume_buffer | float | Y |  |  |
| 19 | bcl_dilution | float | Y |  |  |
| 20 | bcl_calculate_result | float | Y |  |  |
| 21 | bcl_interprete_value | nvarchar(20) | Y |  |  |
| 22 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_bacillus | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_clostridium"></a>
#### t_sw_lab_microbio_clostridium

Rows: **1,407** · Size: 392 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | ctd_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_clostridium | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_clostridium_water"></a>
#### t_sw_lab_microbio_clostridium_water

Rows: **481** · Size: 200 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | ctdw_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_clostridium_water | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_coliform"></a>
#### t_sw_lab_microbio_coliform

Rows: **1,497** · Size: 584 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | coli_colony_count_1 | float | Y |  |  |
| 11 | coli_colony_count_2 | float | Y |  |  |
| 12 | coli_volume_buffer | float | Y |  |  |
| 13 | coli_dilution | float | Y |  |  |
| 14 | coli_calculate_value | float | Y |  |  |
| 15 | coli_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_microbio_coliform | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_coliform_hand"></a>
#### t_sw_lab_microbio_coliform_hand

Rows: **508** · Size: 200 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:44

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | colih_colony_count_1 | float | Y |  |  |
| 11 | colih_colony_count_2 | float | Y |  |  |
| 12 | colih_volume_buffer | float | Y |  |  |
| 13 | colih_dilution | float | Y |  |  |
| 14 | colih_calculate_value | float | Y |  |  |
| 15 | colih_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 17 | colih_plate_no | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_coliform_hand | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_coliform_mpn"></a>
#### t_sw_lab_microbio_coliform_mpn

Rows: **481** · Size: 200 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | clfm_positive_tube_1 | float | Y |  |  |
| 11 | clfm_positive_tube_2 | float | Y |  |  |
| 12 | clfm_positive_tube_3 | float | Y |  |  |
| 13 | clfm_interprete_value | nvarchar(20) | Y |  |  |
| 14 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_coliform_mpn_1 | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_ecoli"></a>
#### t_sw_lab_microbio_ecoli

Rows: **1,497** · Size: 520 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | ecl_colony_count_1 | float | Y |  |  |
| 11 | ecl_colony_count_2 | float | Y |  |  |
| 12 | ecl_volume_buffer | float | Y |  |  |
| 13 | ecl_dilution | float | Y |  |  |
| 14 | ecl_calculate_value | float | Y |  |  |
| 15 | ecl_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_ecoli | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_ecoli_hand"></a>
#### t_sw_lab_microbio_ecoli_hand

Rows: **508** · Size: 200 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | eclh_colony_count_1 | float | Y |  |  |
| 11 | eclh_colony_count_2 | float | Y |  |  |
| 12 | eclh_volume_buffer | float | Y |  |  |
| 13 | eclh_dilution | float | Y |  |  |
| 14 | eclh_calculate_value | float | Y |  |  |
| 15 | eclh_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 17 | eclh_plate_no | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_ecoli_hand | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_ecoli_mpn"></a>
#### t_sw_lab_microbio_ecoli_mpn

Rows: **481** · Size: 200 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | eclm_positive_tube_1 | float | Y |  |  |
| 11 | eclm_positive_tube_2 | float | Y |  |  |
| 12 | eclm_positive_tube_3 | float | Y |  |  |
| 13 | eclm_mpn | nvarchar(20) | Y |  |  |
| 14 | eclm_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_coliform_mpn | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_mpn_standard"></a>
#### t_sw_lab_microbio_mpn_standard

Rows: **24** · Size: 72 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | mpn_id | uniqueidentifier | N | PK |  |
| 2 | pt1 | float | N |  |  |
| 3 | pt2 | float | N |  |  |
| 4 | pt3 | float | N |  |  |
| 5 | mpn | nvarchar(20) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_mpn_standard | CLUSTERED | PK | mpn_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_residue"></a>
#### t_sw_lab_microbio_residue

Rows: **481** · Size: 200 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | rcl_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_residue | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_salmonella"></a>
#### t_sw_lab_microbio_salmonella

Rows: **1,407** · Size: 456 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | sm_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_salmonella | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_salmonella_hand"></a>
#### t_sw_lab_microbio_salmonella_hand

Rows: **508** · Size: 200 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | smh_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 12 | smh_plate_no | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_salmonella_hand | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_salmonella_water"></a>
#### t_sw_lab_microbio_salmonella_water

Rows: **481** · Size: 200 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | smw_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_salmonella_water | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_stap"></a>
#### t_sw_lab_microbio_stap

Rows: **1,407** · Size: 520 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | stp_colony_count_1 | float | Y |  |  |
| 11 | stp_colony_count_2 | float | Y |  |  |
| 12 | stp_volume_buffer | float | Y |  |  |
| 13 | stp_dilution | float | Y |  |  |
| 14 | stp_calculate_value | float | Y |  |  |
| 15 | stp_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_stap | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_stap_hand"></a>
#### t_sw_lab_microbio_stap_hand

Rows: **508** · Size: 200 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | stph_colony_count_1 | float | Y |  |  |
| 11 | stph_colony_count_2 | float | Y |  |  |
| 12 | stph_volume_buffer | float | Y |  |  |
| 13 | stph_dilution | float | Y |  |  |
| 14 | stph_calculate_value | float | Y |  |  |
| 15 | stph_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 17 | stph_plate_no | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_stap_hand | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_stap_nd"></a>
#### t_sw_lab_microbio_stap_nd

Rows: **481** · Size: 200 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | stn_interprete_value | nvarchar(20) | Y |  |  |
| 11 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_stap_nd | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_tpc"></a>
#### t_sw_lab_microbio_tpc

Rows: **1,497** · Size: 520 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | tpc_colony_count_1 | float | Y |  |  |
| 11 | tpc_colony_count_2 | float | Y |  |  |
| 12 | tpc_volume_buffer | float | Y |  |  |
| 13 | tpc_dilution | float | Y |  |  |
| 14 | tpc_calculate_value | float | Y |  |  |
| 15 | tpc_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_tpc | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_tpc_air"></a>
#### t_sw_lab_microbio_tpc_air

Rows: **2,317** · Size: 712 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | tpca_colony_count | float | Y |  |  |
| 11 | tpca_interprete_value | nvarchar(20) | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_tpc_air | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_tpc_hand"></a>
#### t_sw_lab_microbio_tpc_hand

Rows: **508** · Size: 200 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | tpch_colony_count_1 | float | Y |  |  |
| 11 | tpch_colony_count_2 | float | Y |  |  |
| 12 | tpch_volume_buffer | float | Y |  |  |
| 13 | tpch_dilution | float | Y |  |  |
| 14 | tpch_calculate_value | float | Y |  |  |
| 15 | tpch_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |
| 17 | tch_plate_no | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_tpc_hand | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_tpc_water"></a>
#### t_sw_lab_microbio_tpc_water

Rows: **482** · Size: 200 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | tpcw_colony_count_1 | float | Y |  |  |
| 11 | tpcw_colony_count_2 | float | Y |  |  |
| 12 | tpcw_dilution | float | Y |  |  |
| 13 | tpcw_calculate_value | float | Y |  |  |
| 14 | tpcw_interprete_value | nvarchar(20) | Y |  |  |
| 15 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_tpc_water | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_yeast_mold"></a>
#### t_sw_lab_microbio_yeast_mold

Rows: **676** · Size: 328 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | ym_colony_count_1 | float | Y |  |  |
| 11 | ym_colony_count_2 | float | Y |  |  |
| 12 | ym_volume_buffer | float | Y |  |  |
| 13 | ym_dilution | float | Y |  |  |
| 14 | ym_calculate_value | float | Y |  |  |
| 15 | ym_interprete_value | nvarchar(20) | Y |  |  |
| 16 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_yeast_mold | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

<a id="t_sw_lab_microbio_yeast_mold_air"></a>
#### t_sw_lab_microbio_yeast_mold_air

Rows: **2,317** · Size: 648 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | microbio_lab_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | Y | FK→t_sw_swab_qaqc_scan.swab_qaqc_scan_id |  |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 6 | receive_date | date | Y |  |  |
| 7 | test_by | nvarchar(50) | Y |  |  |
| 8 | test_date | datetime | Y |  |  |
| 9 | remark | nvarchar(500) | Y |  |  |
| 10 | yma_colony_count | float | Y |  |  |
| 11 | yma_interprete_value | nvarchar(20) | Y |  |  |
| 12 | manage_method_item_id | uniqueidentifier | Y | FK→t_sw_manage_method_item.manage_method_item_id |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_lab_microbio_yeast_mold_air | CLUSTERED | PK | microbio_lab_id |  | 0/0/0/0 |

### Module: Swab & Waste-water - workflow / master

<a id="t_sw_analysis_method"></a>
#### t_sw_analysis_method

Rows: **29** · Size: 72 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | analysis_method_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | test_item_no | nvarchar(50) | Y |  |  |
| 3 | test_item_name | nvarchar(100) | Y |  |  |
| 4 | test_method_name | nvarchar(100) | Y |  |  |
| 5 | analysis_group | nvarchar(50) | Y |  |  |
| 6 | remark | nvarchar(255) | Y |  |  |
| 7 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 8 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 9 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 10 | update_by | nvarchar(25) | Y |  |  |
| 11 | update_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_analysis_method | CLUSTERED | PK | analysis_method_id |  | 0/4/0/0 |

Referenced by: `t_sw_manage_method_item`(analysis_method_id)

<a id="t_sw_building"></a>
#### t_sw_building

Rows: **10** · Size: 72 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | building_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | building_code | nvarchar(50) | N |  |  |
| 3 | building_name | nvarchar(250) | Y |  |  |
| 4 | building_description | nvarchar(250) | Y |  |  |
| 5 | building_group | nvarchar(50) | Y |  |  |
| 6 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 7 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_building | CLUSTERED | PK | building_id |  | 0/28/0/0 |

<a id="t_sw_building_item"></a>
#### t_sw_building_item

Rows: **291** · Size: 200 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | building_item_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | building_code | nvarchar(50) | N |  |  |
| 3 | item_master_id | uniqueidentifier | N | FK→t_sw_item.item_master_id |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 8 | product_group | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_building_item | CLUSTERED | PK | building_item_id |  | 0/6/0/0 |

<a id="t_sw_building_user"></a>
#### t_sw_building_user

Rows: **305** · Size: 200 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | building_user_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | building_code | nvarchar(50) | N |  |  |
| 3 | user_id | nvarchar(50) | N |  |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_building_user | CLUSTERED | PK | building_user_id |  | 0/36/0/0 |

<a id="t_sw_com_combobox_item"></a>
#### t_sw_com_combobox_item

Rows: **101** · Size: 200 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | combobox_item_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | group_name | varchar(50) | N |  |  |
| 3 | value_member | nvarchar(50) | N |  |  |
| 4 | display_member | nvarchar(50) | N |  |  |
| 5 | description | nvarchar(255) | Y |  |  |
| 6 | display_sequence | int | Y |  |  |
| 7 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 8 | create_by | nvarchar(25) | N |  | DEFAULT (N'System') |
| 9 | create_datetime | datetime | N |  | DEFAULT (getdate()) |
| 10 | update_by | nvarchar(25) | Y |  |  |
| 11 | update_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | N |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_com_combobox_item | CLUSTERED | PK | combobox_item_id |  | 0/187/0/0 |

<a id="t_sw_item"></a>
#### t_sw_item

Rows: **283** · Size: 136 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_master_id | uniqueidentifier | N | PK |  |
| 2 | category_id | uniqueidentifier | N | FK→t_wms_category.category_id | Item Category used for categorizing items. |
| 3 | item_number | varchar(50) | Y |  |  |
| 4 | item_description | varchar(500) | Y |  |  |
| 5 | work_type | nvarchar(50) | Y |  |  |
| 6 | remark | varchar(500) | Y |  |  |
| 7 | is_active | nchar(3) | Y |  |  |
| 8 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 9 | create_by | nvarchar(25) | Y |  |  |
| 10 | update_date | datetime | Y |  |  |
| 11 | update_by | nvarchar(25) | Y |  |  |
| 12 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 13 | is_machine_name | nchar(3) | Y |  | DEFAULT (N'NO') |
| 14 | is_name | nchar(3) | Y |  | DEFAULT (N'NO') |
| 15 | is_hopper_name | nchar(3) | Y |  | DEFAULT (N'NO') |
| 16 | is_number | nchar(3) | Y |  | DEFAULT (N'NO') |
| 17 | is_option_sub_name | nchar(3) | Y |  | DEFAULT (N'NO') |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_item | CLUSTERED | PK | item_master_id |  | 7/9/0/0 |

Referenced by: `t_sw_building_item`(item_master_id), `t_sw_item_subname`(item_master_id), `t_sw_manage_method_item`(item_master_id), `t_sw_swab_plan_item`(item_master_id), `t_sw_swab_receive`(item_master_id), `t_sw_waste_water_receive`(item_master_id), `t_sw_waste_water_sampling_plan`(item_master_id)

<a id="t_sw_item_subname"></a>
#### t_sw_item_subname

Rows: **30** · Size: 72 KB · Created: 2024-07-01 14:55:52 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_subname_id | uniqueidentifier | N | PK |  |
| 2 | building_code | nvarchar(50) | N |  |  |
| 3 | item_master_id | uniqueidentifier | N | FK→t_sw_item.item_master_id |  |
| 4 | subname | nvarchar(25) | N |  |  |
| 5 | is_active | nchar(3) | Y |  |  |
| 6 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 7 | create_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | update_by | nvarchar(25) | Y |  |  |
| 10 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_item_subname | CLUSTERED | PK | item_subname_id |  | 0/1/0/0 |

<a id="t_sw_manage_method_item"></a>
#### t_sw_manage_method_item

Rows: **1,250** · Size: 456 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | manage_method_item_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | item_master_id | uniqueidentifier | N | FK→t_sw_item.item_master_id | DEFAULT (newid()) |
| 3 | analysis_method_id | uniqueidentifier | N | FK→t_sw_analysis_method.analysis_method_id | DEFAULT (newid()) |
| 4 | prefix_limit_id | uniqueidentifier | N | FK→t_lims_prefix_limit.prefix_limit_id | DEFAULT (newid()) |
| 5 | frequency_type | nvarchar(100) | Y |  |  |
| 6 | standard_result | nvarchar(50) | Y |  |  |
| 7 | standard_result_between | nvarchar(50) | Y |  |  |
| 8 | test_unit | nvarchar(50) | Y |  |  |
| 9 | test_days | int | N |  |  |
| 10 | chemical_lab | nvarchar(50) | Y |  |  |
| 11 | microbio_lab | nvarchar(50) | Y |  |  |
| 12 | bottle_type | nvarchar(50) | Y |  |  |
| 13 | is_active | nvarchar(3) | N |  | DEFAULT ('YES'); Valid values are : YES : Active,  NO : InActive |
| 14 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 15 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 16 | update_by | nvarchar(25) | Y |  |  |
| 17 | update_date | datetime | Y |  |  |
| 18 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 19 | report_sequence | int | Y |  |  |
| 20 | zoning | nvarchar(50) | Y |  |  |
| 21 | remark | nvarchar(500) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_manage_method_item | CLUSTERED | PK | manage_method_item_id |  | 0/5/0/0 |

Referenced by: `t_sw_lab_chemical_bod`(manage_method_item_id), `t_sw_lab_chemical_cod`(manage_method_item_id), `t_sw_lab_chemical_ds`(manage_method_item_id), `t_sw_lab_chemical_ntg`(manage_method_item_id), `t_sw_lab_chemical_oil`(manage_method_item_id), `t_sw_lab_chemical_ph`(manage_method_item_id), `t_sw_lab_chemical_ss`(manage_method_item_id), `t_sw_lab_microbio_bacillus`(manage_method_item_id), `t_sw_lab_microbio_clostridium_water`(manage_method_item_id), `t_sw_lab_microbio_clostridium`(manage_method_item_id), `t_sw_lab_microbio_coliform_hand`(manage_method_item_id), `t_sw_lab_microbio_coliform_mpn`(manage_method_item_id), `t_sw_lab_microbio_coliform`(manage_method_item_id), `t_sw_lab_microbio_ecoli_hand`(manage_method_item_id), `t_sw_lab_microbio_ecoli_mpn`(manage_method_item_id), `t_sw_lab_microbio_ecoli`(manage_method_item_id), `t_sw_lab_microbio_residue`(manage_method_item_id), `t_sw_lab_microbio_salmonella_hand`(manage_method_item_id), `t_sw_lab_microbio_salmonella_water`(manage_method_item_id), `t_sw_lab_microbio_salmonella`(manage_method_item_id), `t_sw_lab_microbio_stap_hand`(manage_method_item_id), `t_sw_lab_microbio_stap_nd`(manage_method_item_id), `t_sw_lab_microbio_stap`(manage_method_item_id), `t_sw_lab_microbio_tpc_air`(manage_method_item_id), `t_sw_lab_microbio_tpc_hand`(manage_method_item_id), `t_sw_lab_microbio_tpc_water`(manage_method_item_id), `t_sw_lab_microbio_tpc`(manage_method_item_id), `t_sw_lab_microbio_yeast_mold_air`(manage_method_item_id), `t_sw_lab_microbio_yeast_mold`(manage_method_item_id), `t_sw_swab_qaqc_analysis_test`(manage_method_item_id), `t_sw_waste_water_qaqc_analysis_test`(manage_method_item_id)

<a id="t_sw_product_group"></a>
#### t_sw_product_group

Rows: **16** · Size: 72 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | product_group_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | work_type | nvarchar(50) | Y |  |  |
| 3 | product_group_name | nvarchar(50) | N |  |  |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_product_group | CLUSTERED | PK | product_group_id |  | 0/17/0/0 |

<a id="t_sw_qaqc_analysis_transaction"></a>
#### t_sw_qaqc_analysis_transaction

Rows: **47,217** · Size: 9,800 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | log_type | nvarchar(25) | Y |  |  |
| 3 | qaqc_scan_id | uniqueidentifier | N |  |  |
| 4 | manage_method_item_id | uniqueidentifier | N |  |  |
| 5 | result | nvarchar(50) | N |  |  |
| 6 | result_between | nvarchar(50) | Y |  |  |
| 7 | receive_date | datetime | Y |  |  |
| 8 | transation_by | nvarchar(50) | Y |  |  |
| 9 | transaction_date | datetime | Y |  |  |
| 10 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_qaqc_analysis_transaction | CLUSTERED | PK | tran_id |  | 0/5/0/5 |

<a id="t_sw_running_item"></a>
#### t_sw_running_item

Rows: **1** · Size: 72 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_sw_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | running_number | int | Y |  |  |
| 3 | digit | int | Y |  |  |
| 4 | prefix | nvarchar(3) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_running_item | CLUSTERED | PK | running_sw_id |  | 0/0/0/0 |

<a id="t_sw_running_swab_plan"></a>
#### t_sw_running_swab_plan

Rows: **316** · Size: 72 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | year | varchar(4) | N |  |  |
| 3 | month | nvarchar(2) | N |  |  |
| 4 | day | nvarchar(2) | N |  |  |
| 5 | running | int | N |  |  |
| 6 | prefix | nvarchar(5) | Y |  |  |
| 7 | sufix | nvarchar(5) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_running_swab_plan | CLUSTERED | PK | running_id |  | 0/1/0/1 |

<a id="t_sw_running_waste_water_receive"></a>
#### t_sw_running_waste_water_receive

Rows: **370** · Size: 72 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | running_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | year | varchar(4) | N |  |  |
| 3 | month | nvarchar(2) | N |  |  |
| 4 | day | nvarchar(2) | N |  |  |
| 5 | running | int | N |  |  |
| 6 | prefix | nvarchar(5) | Y |  |  |
| 7 | sufix | nvarchar(5) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_running_waste_water_receive | CLUSTERED | PK | running_id |  | 0/0/0/0 |

<a id="t_sw_swab_plan_detail"></a>
#### t_sw_swab_plan_detail

Rows: **955** · Size: 200 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | swab_detail_id | uniqueidentifier | N | PK |  |
| 2 | swab_header_id | uniqueidentifier | N | FK→t_sw_swab_plan_header.swab_header_id | DEFAULT (newid()) |
| 3 | request_date | date | Y |  |  |
| 4 | description | nvarchar(500) | Y |  |  |
| 5 | remark | nvarchar(500) | Y |  |  |
| 6 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_swab_plan_detail | CLUSTERED | PK | swab_detail_id |  | 0/2/0/0 |

Referenced by: `t_sw_swab_receive`(swab_detail_id)

<a id="t_sw_swab_plan_header"></a>
#### t_sw_swab_plan_header

Rows: **954** · Size: 328 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | swab_header_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | swab_number | nvarchar(20) | Y |  |  |
| 3 | building_code | nvarchar(50) | Y |  |  |
| 4 | work_type | nvarchar(50) | Y |  |  |
| 5 | product_group | nvarchar(50) | Y |  |  |
| 6 | remark | nvarchar(500) | Y |  |  |
| 7 | is_schedule | nvarchar(3) | Y |  |  |
| 8 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 9 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 10 | update_by | nvarchar(25) | Y |  |  |
| 11 | update_date | datetime | Y |  |  |
| 12 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 13 | plan_status | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_swab_receive | CLUSTERED | PK | swab_header_id |  | 0/4/0/0 |

Referenced by: `t_sw_swab_plan_detail`(swab_header_id), `t_sw_swab_plan_item`(swab_header_id)

<a id="t_sw_swab_plan_item"></a>
#### t_sw_swab_plan_item

Rows: **5,622** · Size: 840 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | swab_item_id | uniqueidentifier | N | PK |  |
| 2 | swab_header_id | uniqueidentifier | N | FK→t_sw_swab_plan_header.swab_header_id | DEFAULT (newid()) |
| 3 | item_master_id | uniqueidentifier | N | FK→t_sw_item.item_master_id |  |
| 4 | item_number | varchar(50) | Y |  |  |
| 5 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_swab_plan_item | CLUSTERED | PK | swab_item_id |  | 0/1/0/0 |

<a id="t_sw_swab_qaqc_analysis_test"></a>
#### t_sw_swab_qaqc_analysis_test

Rows: **21,923** · Size: 9,416 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | swab_analysis_test_id | uniqueidentifier | N | PK |  |
| 2 | swab_qaqc_scan_id | uniqueidentifier | N |  |  |
| 3 | manage_method_item_id | uniqueidentifier | N | FK→t_sw_manage_method_item.manage_method_item_id | DEFAULT (newid()) |
| 4 | result | nvarchar(50) | N |  |  |
| 5 | result_between | nvarchar(50) | Y |  |  |
| 6 | standard_result | nvarchar(50) | Y |  |  |
| 7 | standard_result_between | nvarchar(50) | Y |  |  |
| 8 | prefix_limit | nvarchar(50) | Y |  |  |
| 9 | frequency_type | nvarchar(100) | Y |  |  |
| 10 | test_unit | nvarchar(50) | Y |  |  |
| 11 | remark | nvarchar(500) | Y |  |  |
| 12 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 13 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 14 | update_by | nvarchar(25) | Y |  |  |
| 15 | update_date | datetime | Y |  |  |
| 16 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 17 | is_tester_submit | bit | Y |  |  |
| 18 | is_tester_submit_by | nvarchar(50) | Y |  |  |
| 19 | is_tester_submit_date | datetime | Y |  |  |
| 20 | is_tester_submit_remark | varchar(500) | Y |  |  |
| 21 | is_reviewer_submit | bit | Y |  |  |
| 22 | is_reviewer_submit_by | nvarchar(50) | Y |  |  |
| 23 | is_reviewer_submit_date | datetime | Y |  |  |
| 24 | is_reviewer_submit_remark | varchar(500) | Y |  |  |
| 25 | is_supervisor_submit | bit | Y |  |  |
| 26 | is_supervisor_submit_by | nvarchar(50) | Y |  |  |
| 27 | is_supervisor_submit_date | datetime | Y |  |  |
| 28 | is_supervisor_submit_remark | varchar(500) | Y |  |  |
| 29 | is_supervisor_submit_status | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_swab_qaqc_analysis_test | CLUSTERED | PK | swab_analysis_test_id |  | 0/4/0/0 |

<a id="t_sw_swab_qaqc_scan"></a>
#### t_sw_swab_qaqc_scan

Rows: **4,945** · Size: 1,864 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | swab_qaqc_scan_id | uniqueidentifier | N | PK |  |
| 2 | swab_receive_id | uniqueidentifier | N | FK→t_sw_swab_receive.swab_receive_id | DEFAULT (newid()) |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | machine_name | nvarchar(50) | Y |  | DEFAULT (N'NO') |
| 6 | name | nvarchar(50) | Y |  | DEFAULT (N'NO') |
| 7 | hopper_name | nvarchar(50) | Y |  | DEFAULT (N'NO') |
| 8 | number | nvarchar(50) | Y |  | DEFAULT (N'NO') |
| 9 | sub_name | nvarchar(50) | Y |  | DEFAULT (N'NO') |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 12 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 13 | update_by | nvarchar(25) | Y |  |  |
| 14 | update_date | datetime | Y |  |  |
| 15 | qc_center_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 16 | qc_center_scan_by | nvarchar(50) | Y |  |  |
| 17 | qc_center_scan_date | datetime | Y |  |  |
| 18 | qc_supervisor_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 19 | qc_supervisor_by | nvarchar(50) | Y |  |  |
| 20 | qc_supervisor_date | datetime | Y |  |  |
| 21 | qc_supervisor_remark | nvarchar(500) | Y |  |  |
| 22 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 23 | microbio_plate_no | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_swab_qaqc_scan | CLUSTERED | PK | swab_qaqc_scan_id |  | 0/4/0/0 |

Referenced by: `t_sw_lab_microbio_bacillus`(swab_qaqc_scan_id), `t_sw_lab_microbio_clostridium_water`(swab_qaqc_scan_id), `t_sw_lab_microbio_clostridium`(swab_qaqc_scan_id), `t_sw_lab_microbio_coliform_hand`(swab_qaqc_scan_id), `t_sw_lab_microbio_coliform_mpn`(swab_qaqc_scan_id), `t_sw_lab_microbio_coliform`(swab_qaqc_scan_id), `t_sw_lab_microbio_ecoli_hand`(swab_qaqc_scan_id), `t_sw_lab_microbio_ecoli_mpn`(swab_qaqc_scan_id), `t_sw_lab_microbio_ecoli`(swab_qaqc_scan_id), `t_sw_lab_microbio_residue`(swab_qaqc_scan_id), `t_sw_lab_microbio_salmonella_hand`(swab_qaqc_scan_id), `t_sw_lab_microbio_salmonella_water`(swab_qaqc_scan_id), `t_sw_lab_microbio_salmonella`(swab_qaqc_scan_id), `t_sw_lab_microbio_stap_hand`(swab_qaqc_scan_id), `t_sw_lab_microbio_stap_nd`(swab_qaqc_scan_id), `t_sw_lab_microbio_stap`(swab_qaqc_scan_id), `t_sw_lab_microbio_tpc_air`(swab_qaqc_scan_id), `t_sw_lab_microbio_tpc_hand`(swab_qaqc_scan_id), `t_sw_lab_microbio_tpc_water`(swab_qaqc_scan_id), `t_sw_lab_microbio_tpc`(swab_qaqc_scan_id), `t_sw_lab_microbio_yeast_mold_air`(swab_qaqc_scan_id), `t_sw_lab_microbio_yeast_mold`(swab_qaqc_scan_id)

<a id="t_sw_swab_receive"></a>
#### t_sw_swab_receive

Rows: **5,652** · Size: 2,504 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | swab_receive_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | swab_detail_id | uniqueidentifier | Y | FK→t_sw_swab_plan_detail.swab_detail_id |  |
| 3 | swab_number | nvarchar(20) | Y |  |  |
| 4 | building_code | nvarchar(50) | Y |  |  |
| 5 | work_type | nvarchar(50) | Y |  |  |
| 6 | product_group | nvarchar(50) | Y |  |  |
| 7 | item_master_id | uniqueidentifier | N | FK→t_sw_item.item_master_id |  |
| 8 | item_number | varchar(50) | Y |  |  |
| 9 | request_date | date | Y |  |  |
| 10 | remark | nvarchar(500) | Y |  |  |
| 11 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 12 | create_by | nvarchar(25) | N |  |  |
| 13 | update_date | datetime | Y |  | DEFAULT (getdate()) |
| 14 | update_by | nvarchar(25) | Y |  |  |
| 15 | approve_status | nvarchar(25) | Y |  |  |
| 16 | approve_by | nvarchar(25) | Y |  |  |
| 17 | approve_date | datetime | Y |  |  |
| 18 | approve_remark | nvarchar(500) | Y |  |  |
| 19 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 20 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 21 | supervisor_submit_date | datetime | Y |  |  |
| 22 | supervisor_submit_remark | nvarchar(500) | Y |  |  |
| 23 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 24 | qr_scan | nvarchar(100) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_swab_receive_1 | CLUSTERED | PK | swab_receive_id |  | 0/9/0/0 |

Referenced by: `t_sw_swab_qaqc_scan`(swab_receive_id)

<a id="t_sw_transaction"></a>
#### t_sw_transaction

Rows: **75,068** · Size: 23,048 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | tran_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | transaction_type | nvarchar(50) | Y |  |  |
| 3 | work_type | nvarchar(50) | Y |  |  |
| 4 | building | nvarchar(50) | Y |  |  |
| 5 | log_type | nvarchar(50) | Y |  |  |
| 6 | item_master_id | uniqueidentifier | Y |  |  |
| 7 | request_date | datetime | Y |  |  |
| 8 | status | nvarchar(50) | Y |  | DEFAULT ('OPEN') |
| 9 | status_submit | nvarchar(50) | Y |  |  |
| 10 | submit_by | nvarchar(50) | Y |  |  |
| 11 | submit_date | datetime | Y |  |  |
| 12 | transation_by | nvarchar(50) | Y |  |  |
| 13 | transaction_date | datetime | Y |  |  |
| 14 | remark_qaqc | nvarchar(100) | Y |  |  |
| 15 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_transaction | CLUSTERED | PK | tran_id |  | 0/1/0/0 |

<a id="t_sw_uom"></a>
#### t_sw_uom

Rows: **0** · Size: 0 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | uom_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | uom | nvarchar(50) | Y |  |  |
| 3 | description | nvarchar(200) | Y |  | Description. |
| 4 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 5 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM'); User ID of the person that create the record. |
| 6 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 7 | update_by | nvarchar(25) | Y |  |  |
| 8 | update_date | datetime | Y |  |  |
| 9 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_uom | CLUSTERED | PK | uom_id |  | 0/0/0/0 |

<a id="t_sw_waste_water_qaqc_analysis_test"></a>
#### t_sw_waste_water_qaqc_analysis_test

Rows: **1,592** · Size: 712 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | waste_water_analysis_test_id | uniqueidentifier | N | PK |  |
| 2 | waste_water_qaqc_scan_id | uniqueidentifier | N | FK→t_sw_waste_water_qaqc_scan.waste_water_qaqc_scan_id |  |
| 3 | manage_method_item_id | uniqueidentifier | N | FK→t_sw_manage_method_item.manage_method_item_id | DEFAULT (newid()) |
| 4 | result | nvarchar(50) | N |  |  |
| 5 | result_between | nvarchar(50) | Y |  |  |
| 6 | standard_result | nvarchar(50) | Y |  |  |
| 7 | standard_result_between | nvarchar(50) | Y |  |  |
| 8 | prefix_limit | nvarchar(50) | Y |  |  |
| 9 | frequency_type | nvarchar(100) | Y |  |  |
| 10 | test_unit | nvarchar(50) | Y |  |  |
| 11 | remark | nvarchar(500) | Y |  |  |
| 12 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 13 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 14 | update_by | nvarchar(25) | Y |  |  |
| 15 | update_date | datetime | Y |  |  |
| 16 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 17 | is_tester_submit | bit | Y |  |  |
| 18 | is_tester_submit_by | nvarchar(50) | Y |  |  |
| 19 | is_tester_submit_date | datetime | Y |  |  |
| 20 | is_tester_submit_remark | varchar(500) | Y |  |  |
| 21 | is_reviewer_submit | bit | Y |  |  |
| 22 | is_reviewer_submit_by | nvarchar(50) | Y |  |  |
| 23 | is_reviewer_submit_date | datetime | Y |  |  |
| 24 | is_reviewer_submit_remark | varchar(500) | Y |  |  |
| 25 | is_supervisor_submit | bit | Y |  |  |
| 26 | is_supervisor_submit_by | nvarchar(50) | Y |  |  |
| 27 | is_supervisor_submit_date | datetime | Y |  |  |
| 28 | is_supervisor_submit_remark | varchar(500) | Y |  |  |
| 29 | is_supervisor_submit_status | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_waste_water_qaqc_analysis_test | CLUSTERED | PK | waste_water_analysis_test_id |  | 0/0/0/0 |

<a id="t_sw_waste_water_qaqc_scan"></a>
#### t_sw_waste_water_qaqc_scan

Rows: **451** · Size: 200 KB · Created: 2024-07-01 14:55:53 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | waste_water_qaqc_scan_id | uniqueidentifier | N | PK |  |
| 2 | waste_water_receive_id | uniqueidentifier | N | FK→t_sw_waste_water_receive.waste_water_receive_id | DEFAULT (newid()) |
| 3 | item_number | nvarchar(50) | Y |  |  |
| 4 | item_description | nvarchar(500) | Y |  |  |
| 5 | remark | nvarchar(500) | Y |  |  |
| 6 | create_by | nvarchar(25) | N |  | User ID of the person that create the record. |
| 7 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 8 | update_by | nvarchar(25) | Y |  |  |
| 9 | update_date | datetime | Y |  |  |
| 10 | qc_center_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 11 | qc_center_scan_by | nvarchar(50) | Y |  |  |
| 12 | qc_center_scan_date | datetime | Y |  |  |
| 13 | qc_supervisor_status | nvarchar(15) | Y |  | DEFAULT (N'NONE') |
| 14 | qc_supervisor_by | nvarchar(50) | Y |  |  |
| 15 | qc_supervisor_date | datetime | Y |  |  |
| 16 | qc_supervisor_remark | nvarchar(500) | Y |  |  |
| 17 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_waste_water_qaqc_scan | CLUSTERED | PK | waste_water_qaqc_scan_id |  | 0/0/0/0 |

Referenced by: `t_sw_lab_chemical_bod`(waste_water_qaqc_scan_id), `t_sw_lab_chemical_cod`(waste_water_qaqc_scan_id), `t_sw_lab_chemical_ds`(waste_water_qaqc_scan_id), `t_sw_lab_chemical_ntg`(waste_water_qaqc_scan_id), `t_sw_lab_chemical_oil`(waste_water_qaqc_scan_id), `t_sw_lab_chemical_ph`(waste_water_qaqc_scan_id), `t_sw_lab_chemical_ss`(waste_water_qaqc_scan_id), `t_sw_waste_water_qaqc_analysis_test`(waste_water_qaqc_scan_id)

<a id="t_sw_waste_water_receive"></a>
#### t_sw_waste_water_receive

Rows: **451** · Size: 264 KB · Created: 2024-07-01 14:55:54 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | waste_water_receive_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | waste_water_number | nvarchar(20) | Y |  |  |
| 3 | work_type | nvarchar(50) | Y |  |  |
| 4 | item_master_id | uniqueidentifier | N | FK→t_sw_item.item_master_id |  |
| 5 | item_number | varchar(50) | Y |  |  |
| 6 | request_date | date | Y |  |  |
| 7 | remark | nvarchar(500) | Y |  |  |
| 8 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 9 | create_by | nvarchar(25) | N |  |  |
| 10 | update_date | datetime | Y |  | DEFAULT (getdate()) |
| 11 | update_by | nvarchar(25) | Y |  |  |
| 12 | approve_status | nvarchar(25) | Y |  |  |
| 13 | approve_by | nvarchar(25) | Y |  |  |
| 14 | approve_date | datetime | Y |  |  |
| 15 | approve_remark | nvarchar(500) | Y |  |  |
| 16 | supervisor_submit_status | nvarchar(25) | Y |  |  |
| 17 | supervisor_submit_by | nvarchar(25) | Y |  |  |
| 18 | supervisor_submit_date | datetime | Y |  |  |
| 19 | supervisor_submit_remark | nvarchar(500) | Y |  |  |
| 20 | rowversion | timestamp | Y |  | Version of the row. This is used for concurrency control and managing updates to the record. Last system timestamp after change record data. |
| 21 | qr_scan | nvarchar(100) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_waste_water_receive | CLUSTERED | PK | waste_water_receive_id |  | 0/1/0/0 |

Referenced by: `t_sw_waste_water_qaqc_scan`(waste_water_receive_id)

<a id="t_sw_waste_water_sampling_plan"></a>
#### t_sw_waste_water_sampling_plan

Rows: **155** · Size: 72 KB · Created: 2024-09-27 10:43:55 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | waste_water_plan_id | uniqueidentifier | N | PK |  |
| 2 | item_master_id | uniqueidentifier | N | FK→t_sw_item.item_master_id |  |
| 3 | sampling_plan_date | date | Y |  |  |
| 4 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 5 | create_by | nvarchar(25) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_sw_waste_water_sampling_plan | CLUSTERED | PK | waste_water_plan_id |  | 0/1/0/0 |

### Module: Temp / legacy / other

<a id="api_para"></a>
#### API_Para

Rows: **102** · Size: 200 KB · Created: 2019-12-02 23:45:00 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | para_name | nvarchar(100) | N | PK |  |
| 2 | data_field_name | nvarchar(100) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_API_Para | CLUSTERED | PK | para_name |  | 0/0/0/0 |

<a id="rm_master"></a>
#### RM_master

Rows: **981** · Size: 392 KB · Created: 2022-01-26 15:49:42 · Modified: 2022-01-26 15:50:04 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | Raw material code | nvarchar(255) | Y |  |  |
| 2 | Material Type | nvarchar(255) | Y |  |  |
| 3 | Raw material code1 | nvarchar(255) | Y |  |  |
| 4 | Name | nvarchar(255) | Y |  |  |
| 5 | Contamination | bit | N |  |  |
| 6 | Test result | bit | N |  |  |
| 7 | COA | bit | N |  |  |
| 8 | Status | nvarchar(255) | Y |  |  |
| 9 | Remark | nvarchar(255) | Y |  |  |
| 10 | Sensory | float | Y |  |  |
| 11 | MTRM_cSensory_Unit | float | Y |  |  |
| 12 | Unit | nvarchar(255) | Y |  |  |
| 13 | Chemical | float | Y |  |  |
| 14 | MTRM_cChemical_Unit | float | Y |  |  |
| 15 | Unit1 | nvarchar(255) | Y |  |  |
| 16 | Packaging inspection | float | Y |  |  |
| 17 | MTRM_cPhysical_Unit | float | Y |  |  |
| 18 | Unit2 | nvarchar(255) | Y |  |  |
| 19 | Microbio | float | Y |  |  |
| 20 | MTRM_cMicrobio_Unit | float | Y |  |  |
| 21 | Unit3 | nvarchar(255) | Y |  |  |
| 22 | Physical | nvarchar(255) | Y |  |  |
| 23 | Unit4 | nvarchar(255) | Y |  |  |
| 24 | Reserve | float | Y |  |  |
| 25 | MTRM_cReserve_Unit | float | Y |  |  |
| 26 | Unit5 | nvarchar(255) | Y |  |  |
| 27 | Shelf life | float | Y |  |  |
| 28 | Unit6 | nvarchar(255) | Y |  |  |
| 29 | MTSU_cCode | nvarchar(255) | Y |  |  |
| 30 | MTRM_cBuilding | nvarchar(255) | Y |  |  |

<a id="__efmigrationshistory"></a>
#### __EFMigrationsHistory

Rows: **0** · Size: 0 KB · Created: 2026-09-10 10:37:25 · Modified: 2026-09-10 10:37:25

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | MigrationId | nvarchar(150) | N | PK |  |
| 2 | ProductVersion | nvarchar(32) | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK___EFMigrationsHistory | CLUSTERED | PK | MigrationId |  | 0/41/0/0 |

<a id="_tmpana"></a>
#### _tmpAna

Rows: **20** · Size: 72 KB · Created: 2025-07-14 09:06:03 · Modified: 2025-07-14 09:06:03 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | Analysis Group | nvarchar(255) | Y |  |  |
| 2 | Test Item No | nvarchar(255) | Y |  |  |
| 3 | Test Item Name | nvarchar(255) | Y |  |  |
| 4 | Test Method Name | nvarchar(255) | Y |  |  |
| 5 | Analysis Lab | nvarchar(255) | Y |  |  |
| 6 | Active | nvarchar(255) | Y |  |  |
| 7 | Create By | nvarchar(255) | Y |  |  |
| 8 | Create Date | datetime | Y |  |  |
| 9 | Remark | nvarchar(255) | Y |  |  |

<a id="_tmpmachinedata"></a>
#### _tmpMachineData

Rows: **23** · Size: 72 KB · Created: 2026-02-24 13:53:59 · Modified: 2026-02-24 13:53:59 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | iqc_typ | nvarchar(50) | N |  |  |
| 2 | iqc_lab | nvarchar(50) | N |  |  |
| 3 | machine_name | nvarchar(50) | N |  |  |
| 4 | machine_serial | nvarchar(50) | N |  |  |
| 5 | column5 | nvarchar(1) | Y |  |  |
| 6 | column6 | nvarchar(1) | Y |  |  |

<a id="bulkmethod"></a>
#### bulkmethod

Rows: **430** · Size: 264 KB · Created: 2022-09-06 13:50:06 · Modified: 2022-09-06 13:50:06 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | Type | nvarchar(50) | N |  |  |
| 2 | QA_code | nvarchar(50) | N |  |  |
| 3 | Status | nvarchar(50) | N |  |  |
| 4 | Product_name | nvarchar(100) | N |  |  |
| 5 | MTTI_cTestCode | nvarchar(50) | N |  |  |
| 6 | analysis_method_id | nvarchar(50) | N |  |  |
| 7 | Test_item | nvarchar(50) | N |  |  |
| 8 | MTMT_cTestMethod | nvarchar(50) | N |  |  |
| 9 | Test_methode | nvarchar(100) | N |  |  |
| 10 | BTP0_cCodeFreQuency | nvarchar(50) | N |  |  |
| 11 | FQT | nvarchar(50) | N |  |  |
| 12 | column12 | tinyint | N |  |  |
| 13 | MTMT_cPrefixCompire | tinyint | N |  |  |
| 14 | column14 | tinyint | N |  |  |
| 15 | Prefix | nvarchar(50) | N |  |  |
| 16 | Prefix2 | nvarchar(50) | N |  |  |
| 17 | prefix_limit_id | nvarchar(50) | N |  |  |
| 18 | STD_Result | nvarchar(100) | N |  |  |
| 19 | MTMT_cSTDResultBetw | nvarchar(100) | Y |  |  |
| 20 | STD_Result_Between | nvarchar(100) | Y |  |  |
| 21 | MTMT_cUnitTest | nvarchar(50) | N |  |  |
| 22 | Unit_Test | nvarchar(50) | N |  |  |
| 23 | TestDay | tinyint | N |  |  |

<a id="item_amway"></a>
#### item_amway

Rows: **17** · Size: 72 KB · Created: 2020-10-18 21:39:29 · Modified: 2020-10-18 21:39:29 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_master_id | nvarchar(255) | Y |  |  |
| 2 | host_record_id | float | Y |  |  |
| 3 | record_type | nvarchar(255) | Y |  |  |
| 4 | processing_code | nvarchar(255) | Y |  |  |
| 5 | processing_status | nvarchar(255) | Y |  |  |
| 6 | owner_id | nvarchar(255) | Y |  |  |
| 7 | wh_id | nvarchar(255) | Y |  |  |
| 8 | item_category | nvarchar(255) | Y |  |  |
| 9 | item_number | float | Y |  |  |
| 10 | description | nvarchar(255) | Y |  |  |
| 11 | lot_control | nvarchar(255) | Y |  |  |
| 12 | sn_control | nvarchar(255) | Y |  |  |
| 13 | expiry_date_control | nvarchar(255) | Y |  |  |
| 14 | attribute1_control | nvarchar(255) | Y |  |  |
| 15 | attribute2_control | nvarchar(255) | Y |  |  |
| 16 | attribute3_control | nvarchar(255) | Y |  |  |
| 17 | attribute4_control | nvarchar(255) | Y |  |  |
| 18 | attribute5_control | nvarchar(255) | Y |  |  |
| 19 | days_to_expire | nvarchar(255) | Y |  |  |
| 20 | fifo_window | nvarchar(255) | Y |  |  |
| 21 | wh_reorder_point | nvarchar(255) | Y |  |  |
| 22 | wh_reorder_qty | nvarchar(255) | Y |  |  |
| 23 | cost | nvarchar(255) | Y |  |  |
| 24 | price | nvarchar(255) | Y |  |  |
| 25 | dg_code | nvarchar(255) | Y |  |  |
| 26 | inventory_type | nvarchar(255) | Y |  |  |
| 27 | is_kit | nvarchar(255) | Y |  |  |
| 28 | is_bom | nvarchar(255) | Y |  |  |
| 29 | model | nvarchar(255) | Y |  |  |
| 30 | style | nvarchar(255) | Y |  |  |
| 31 | color | nvarchar(255) | Y |  |  |
| 32 | size | nvarchar(255) | Y |  |  |
| 33 | grade | nvarchar(255) | Y |  |  |
| 34 | coo | nvarchar(255) | Y |  |  |
| 35 | min | nvarchar(255) | Y |  |  |
| 36 | max | nvarchar(255) | Y |  |  |
| 37 | is_active | nvarchar(255) | Y |  |  |
| 38 | user_def1 | nvarchar(255) | Y |  |  |
| 39 | user_def2 | nvarchar(255) | Y |  |  |
| 40 | user_def3 | nvarchar(255) | Y |  |  |
| 41 | user_def4 | nvarchar(255) | Y |  |  |
| 42 | user_def5 | nvarchar(255) | Y |  |  |
| 43 | user_def6 | nvarchar(255) | Y |  |  |
| 44 | user_def7 | nvarchar(255) | Y |  |  |
| 45 | user_def8 | nvarchar(255) | Y |  |  |
| 46 | user_def9 | nvarchar(255) | Y |  |  |
| 47 | user_def10 | nvarchar(255) | Y |  |  |
| 48 | create_date | datetime | Y |  |  |
| 49 | create_by | nvarchar(255) | Y |  |  |

<a id="item_uom"></a>
#### item_uom

Rows: **19** · Size: 1,544 KB · Created: 2020-10-18 21:39:29 · Modified: 2020-10-18 21:39:29 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | uom_id | nvarchar(255) | Y |  |  |
| 2 | host_record_id | float | Y |  |  |
| 3 | record_type | nvarchar(255) | Y |  |  |
| 4 | processing_code | nvarchar(255) | Y |  |  |
| 5 | processing_status | nvarchar(255) | Y |  |  |
| 6 | item_number | float | Y |  |  |
| 7 | owner_id | nvarchar(255) | Y |  |  |
| 8 | uom | nvarchar(255) | Y |  |  |
| 9 | conversion_factor | float | Y |  |  |
| 10 | picking_uom | nvarchar(255) | Y |  |  |
| 11 | shipping_uom | nvarchar(255) | Y |  |  |
| 12 | display_ti_hi | nvarchar(255) | Y |  |  |
| 13 | ti_hi_unit_per_layer | nvarchar(255) | Y |  |  |
| 14 | ti_hi_layers_per_uom | nvarchar(255) | Y |  |  |
| 15 | gtin | nvarchar(255) | Y |  |  |
| 16 | length | nvarchar(255) | Y |  |  |
| 17 | width | nvarchar(255) | Y |  |  |
| 18 | height | nvarchar(255) | Y |  |  |
| 19 | weight | nvarchar(255) | Y |  |  |
| 20 | primary_uom | nvarchar(255) | Y |  |  |
| 21 | uom_prompt | nvarchar(255) | Y |  |  |
| 22 | picking_class | nvarchar(255) | Y |  |  |
| 23 | putaway_class | nvarchar(255) | Y |  |  |
| 24 | sequence | nvarchar(255) | Y |  |  |
| 25 | is_active | nvarchar(255) | Y |  |  |
| 26 | create_date | datetime | Y |  |  |
| 27 | create_by | nvarchar(255) | Y |  |  |

<a id="sysdiagrams"></a>
#### sysdiagrams

Rows: **0** · Size: 0 KB · Created: 2020-10-28 14:29:55 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | name | sysname | N |  |  |
| 2 | principal_id | int | N |  |  |
| 3 | diagram_id | int | N | PK | IDENTITY |
| 4 | version | int | Y |  |  |
| 5 | definition | varbinary(max) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK__sysdiagr__C2B05B6146B519AA | CLUSTERED | PK | diagram_id |  | 0/0/0/0 |
| UK_principal_name | NONCLUSTERED | UQ | principal_id,name |  | 0/0/0/0 |

<a id="tresourcedt"></a>
#### tResourceDT

Rows: **24** · Size: 216 KB · Created: 2020-09-21 11:15:23 · Modified: 2020-09-21 11:15:23 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | resource_detail_id | varchar(40) | N |  |  |
| 2 | resource_master_id | varchar(40) | N |  |  |
| 3 | locale_id | varchar(40) | N |  |  |
| 4 | value | nvarchar(max) | N |  |  |
| 5 | create_date | datetime | N |  |  |
| 6 | create_by | nvarchar(25) | N |  |  |
| 7 | rowversion | timestamp | N |  |  |

<a id="tresourcems"></a>
#### tResourceMS

Rows: **12** · Size: 216 KB · Created: 2020-09-21 11:15:23 · Modified: 2020-09-21 11:15:23 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | resource_master_id | varchar(40) | N |  |  |
| 2 | app_id | varchar(40) | N |  |  |
| 3 | resource_group | nvarchar(50) | Y |  |  |
| 4 | resource_form_id | nvarchar(50) | Y |  |  |
| 5 | resource_name | nvarchar(50) | N |  |  |
| 6 | description | nvarchar(100) | Y |  |  |
| 7 | default_value | nvarchar(max) | N |  |  |
| 8 | create_date | datetime | N |  |  |
| 9 | create_by | nvarchar(50) | N |  |  |
| 10 | rowversion | timestamp | N |  |  |

<a id="tempcoa_spec"></a>
#### tempCOA_SPEC

Rows: **457** · Size: 136 KB · Created: 2023-03-10 15:00:12 · Modified: 2023-03-10 15:00:12 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | manage_method_item_id | uniqueidentifier | Y |  |  |
| 2 | item_rm_code | nvarchar(50) | Y |  |  |
| 3 | item_rm_name | nvarchar(100) | Y |  |  |
| 4 | test_item_name | nvarchar(50) | Y |  |  |
| 5 | test_method_name | nvarchar(100) | Y |  |  |
| 6 | prefix_limit | nvarchar(50) | Y |  |  |
| 7 | frequency_type | nvarchar(50) | Y |  |  |
| 8 | standard_result | nvarchar(50) | Y |  |  |
| 9 | standard_result_between | float | Y |  |  |
| 10 | test_unit | nvarchar(50) | Y |  |  |
| 11 | test_days | tinyint | Y |  |  |
| 12 | coa_standard_result | nvarchar(50) | Y |  |  |
| 13 | coa_standard_result_between | nvarchar(50) | Y |  |  |

<a id="tempfixunit"></a>
#### tempFixUnit

Rows: **420** · Size: 72 KB · Created: 2023-03-01 15:19:49 · Modified: 2023-03-01 15:19:49 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | test_unit | nvarchar(50) | N |  |  |
| 2 | manage_method_item_id | uniqueidentifier | N |  |  |

<a id="temp_approve"></a>
#### temp_approve

Rows: **13** · Size: 208 KB · Created: 2024-04-02 19:31:01 · Modified: 2024-04-02 19:31:01 · **HEAP** · **NO PK**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | approve_detail_id | uniqueidentifier | N |  |  |
| 2 | approve_id | uniqueidentifier | N |  |  |
| 3 | document_item_id | uniqueidentifier | Y |  |  |
| 4 | approve_division | nvarchar(50) | Y |  |  |
| 5 | approve_position | nvarchar(50) | Y |  |  |
| 6 | approve_status | nvarchar(50) | Y |  |  |
| 7 | approve_by | nvarchar(25) | Y |  |  |
| 8 | approve_signature | image | Y |  |  |
| 9 | approve_date | datetime | Y |  |  |
| 10 | approve_remark | nvarchar(255) | Y |  |  |
| 11 | approval_route_level_id | uniqueidentifier | N |  |  |
| 12 | approval_route_level_detail_id | uniqueidentifier | N |  |  |
| 13 | approval_route_level_condition_id | uniqueidentifier | N |  |  |
| 14 | assign_by | nvarchar(25) | Y |  |  |
| 15 | approve_by_division | nvarchar(50) | Y |  |  |
| 16 | approve_by_position | nvarchar(50) | Y |  |  |
| 17 | assign_by_signature | image | Y |  |  |
| 18 | assign_date | datetime | Y |  |  |
| 19 | reject_remark | nvarchar(500) | Y |  |  |
| 20 | create_by | nvarchar(25) | N |  |  |
| 21 | create_date | datetime | N |  |  |
| 22 | update_by | nvarchar(25) | Y |  |  |
| 23 | update_date | datetime | Y |  |  |
| 24 | rowversion | timestamp | Y |  |  |
| 25 | assign_remark | nvarchar(500) | Y |  |  |

### Module: WMS host interface

<a id="t_host_wms_carrier"></a>
#### t_host_wms_carrier

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:50:10 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | carrier_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 4 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 5 | carrier_code | nvarchar(40) | N |  |  |
| 6 | name | nvarchar(200) | Y |  |  |
| 7 | description | varchar(200) | Y |  |  |
| 8 | addr_line_1 | nvarchar(300) | Y |  |  |
| 9 | addr_line_2 | nvarchar(300) | Y |  |  |
| 10 | addr_line_3 | nvarchar(300) | Y |  |  |
| 11 | city | nvarchar(50) | Y |  |  |
| 12 | province | nvarchar(50) | Y |  |  |
| 13 | postal_code | nvarchar(50) | Y |  |  |
| 14 | country_code | nvarchar(5) | Y |  |  |
| 15 | country_name | nvarchar(50) | Y |  |  |
| 16 | phone | nvarchar(50) | Y |  |  |
| 17 | fax | nvarchar(50) | Y |  |  |
| 18 | email | nvarchar(50) | Y |  |  |
| 19 | contact | nvarchar(50) | Y |  |  |
| 20 | category | nvarchar(50) | Y |  |  |
| 21 | priority | nvarchar(10) | Y |  |  |
| 22 | is_active | nvarchar(3) | Y |  | DEFAULT (N'YES') |
| 23 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 24 | create_by | nvarchar(25) | N |  |  |
| 25 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_carrier | NONCLUSTERED | PK | carrier_id |  | 0/0/0/0 |

<a id="t_host_wms_customer"></a>
#### t_host_wms_customer

Rows: **0** · Size: 0 KB · Created: 2020-07-31 10:37:08 · Modified: 2024-10-29 11:27:44 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | customer_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 4 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 5 | wh_id | nvarchar(25) | Y |  |  |
| 6 | owner_id | nvarchar(40) | N |  | DEFAULT ('') |
| 7 | customer_code | nvarchar(40) | N |  |  |
| 8 | name | nvarchar(200) | Y |  |  |
| 9 | description | nvarchar(200) | Y |  |  |
| 10 | addr_line_1 | nvarchar(300) | Y |  |  |
| 11 | addr_line_2 | nvarchar(300) | Y |  |  |
| 12 | addr_line_3 | nvarchar(300) | Y |  |  |
| 13 | city | nvarchar(100) | Y |  |  |
| 14 | province | nvarchar(100) | Y |  |  |
| 15 | postal_code | nvarchar(50) | Y |  |  |
| 16 | country_code | nvarchar(10) | Y |  |  |
| 17 | country_name | nvarchar(100) | Y |  |  |
| 18 | phone | nvarchar(50) | Y |  |  |
| 19 | fax | nvarchar(50) | Y |  |  |
| 20 | email | nvarchar(200) | Y |  |  |
| 21 | contact | nvarchar(200) | Y |  |  |
| 22 | category | nvarchar(50) | Y |  |  |
| 23 | priority | nvarchar(2) | Y |  |  |
| 24 | is_active | nvarchar(3) | Y |  | DEFAULT (N'YES') |
| 25 | user_def1 | nvarchar(50) | Y |  |  |
| 26 | user_def2 | nvarchar(50) | Y |  |  |
| 27 | user_def3 | nvarchar(50) | Y |  |  |
| 28 | user_def4 | nvarchar(50) | Y |  |  |
| 29 | user_def5 | nvarchar(50) | Y |  |  |
| 30 | user_def6 | nvarchar(50) | Y |  |  |
| 31 | user_def7 | float | Y |  |  |
| 32 | user_def8 | float | Y |  |  |
| 33 | user_def9 | datetime | Y |  |  |
| 34 | user_def10 | datetime | Y |  |  |
| 35 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 36 | create_by | nvarchar(25) | N |  |  |
| 37 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_customer | NONCLUSTERED | PK | customer_id |  | 0/0/0/0 |

<a id="t_host_wms_customer_ship_to"></a>
#### t_host_wms_customer_ship_to

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:50:04 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | cust_ship_to_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 4 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 5 | wh_id | nvarchar(25) | Y |  |  |
| 6 | owner_id | nvarchar(40) | N |  |  |
| 7 | customer_code | nvarchar(40) | N |  |  |
| 8 | cust_ship_to_code | nvarchar(40) | N |  |  |
| 9 | cust_ship_to_name | nvarchar(200) | Y |  |  |
| 10 | description | varchar(200) | Y |  |  |
| 11 | addr_line_1 | nvarchar(300) | Y |  |  |
| 12 | addr_line_2 | nvarchar(300) | Y |  |  |
| 13 | addr_line_3 | nvarchar(300) | Y |  |  |
| 14 | city | nvarchar(50) | Y |  |  |
| 15 | province | nvarchar(50) | Y |  |  |
| 16 | postal_code | nvarchar(50) | Y |  |  |
| 17 | country_code | nvarchar(5) | Y |  |  |
| 18 | country_name | nvarchar(50) | Y |  |  |
| 19 | phone | nvarchar(50) | Y |  |  |
| 20 | fax | nvarchar(50) | Y |  |  |
| 21 | email | nvarchar(200) | Y |  |  |
| 22 | contact | nvarchar(200) | Y |  |  |
| 23 | category | nvarchar(50) | Y |  |  |
| 24 | priority | nvarchar(2) | Y |  |  |
| 25 | is_active | nvarchar(3) | Y |  | DEFAULT (N'YES') |
| 26 | user_def1 | nvarchar(50) | Y |  |  |
| 27 | user_def2 | nvarchar(50) | Y |  |  |
| 28 | user_def3 | nvarchar(50) | Y |  |  |
| 29 | user_def4 | nvarchar(50) | Y |  |  |
| 30 | user_def5 | nvarchar(50) | Y |  |  |
| 31 | user_def6 | nvarchar(50) | Y |  |  |
| 32 | user_def7 | float | Y |  |  |
| 33 | user_def8 | float | Y |  |  |
| 34 | user_def9 | datetime | Y |  |  |
| 35 | user_def10 | datetime | Y |  |  |
| 36 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 37 | create_by | nvarchar(25) | N |  |  |
| 38 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_wms_customer_ship_to | CLUSTERED | PK | cust_ship_to_id |  | 0/0/0/0 |

<a id="t_host_wms_inbound_lpn_detail"></a>
#### t_host_wms_inbound_lpn_detail

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:35:48 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | inbound_order_master_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | record_type | nvarchar(10) | N |  | DEFAULT ('LPN') |
| 4 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 5 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 6 | document_id | nvarchar(40) | N |  |  |
| 7 | work_order | nvarchar(40) | N |  |  |
| 8 | order_type | nvarchar(10) | Y |  |  |
| 9 | wh_id | nvarchar(25) | N |  |  |
| 10 | sumbox | int | Y |  |  |
| 11 | item_number | nvarchar(40) | Y |  |  |
| 12 | lotnumber | nvarchar(20) | Y |  |  |
| 13 | batchcode | nvarchar(10) | Y |  |  |
| 14 | expirydate | date | Y |  |  |
| 15 | production_date | date | Y |  |  |
| 16 | shelf_life | int | Y |  |  |
| 17 | special_code | nvarchar(10) | Y |  |  |
| 18 | uom | nvarchar(20) | Y |  |  |
| 19 | cost | decimal(9,0) | Y |  |  |
| 20 | price | decimal(9,0) | Y |  |  |
| 21 | inventory_type | nvarchar(50) | Y |  |  |
| 22 | brand | nvarchar(50) | Y |  |  |
| 23 | model | nvarchar(50) | Y |  |  |
| 24 | color | nvarchar(50) | Y |  |  |
| 25 | style | nvarchar(50) | Y |  |  |
| 26 | size | nvarchar(50) | Y |  |  |
| 27 | grade | nvarchar(50) | Y |  |  |
| 28 | user_def1 | nvarchar(50) | Y |  |  |
| 29 | user_def2 | nvarchar(50) | Y |  |  |
| 30 | user_def3 | nvarchar(50) | Y |  |  |
| 31 | user_def4 | nvarchar(50) | Y |  |  |
| 32 | user_def5 | real | Y |  |  |
| 33 | user_def6 | real | Y |  |  |
| 34 | user_def7 | datetime | Y |  |  |
| 35 | create_quantity | int | Y |  |  |
| 36 | sequence | int | N |  |  |
| 37 | number_box | int | N |  |  |
| 38 | barcode | nvarchar(40) | N |  |  |
| 39 | qty_to_print | int | N |  |  |
| 40 | qty_of_unit | decimal(18,4) | N |  |  |
| 41 | lpn | nvarchar(25) | N |  |  |
| 42 | enter_weight | nvarchar(3) | Y |  |  |
| 43 | weight | decimal(8,4) | Y |  |  |
| 44 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 45 | create_by | nvarchar(25) | Y |  | DEFAULT (N'SYSTEM') |
| 46 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_wms_inbound_lpn_detail | CLUSTERED | PK | inbound_order_master_id |  | 0/0/0/0 |

<a id="t_host_wms_inbound_order"></a>
#### t_host_wms_inbound_order

Rows: **0** · Size: 0 KB · Created: 2020-07-31 10:13:36 · Modified: 2024-10-29 11:27:47 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | inbound_order_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | record_type | nvarchar(10) | N |  |  |
| 4 | processing_code | nvarchar(40) | N |  |  |
| 5 | processing_status | nvarchar(40) | N |  |  |
| 6 | wh_id | nvarchar(25) | N |  |  |
| 7 | owner_id | nvarchar(40) | N |  |  |
| 8 | order_number | nvarchar(50) | N |  |  |
| 9 | type | nvarchar(30) | N |  |  |
| 10 | supplier_code | nvarchar(40) | Y |  |  |
| 11 | customer_code | nvarchar(40) | Y |  |  |
| 12 | order_create_date | datetime | N |  | DEFAULT (getdate()) |
| 13 | order_status | nvarchar(10) | N |  | DEFAULT (N'OPEN') |
| 14 | expected_delivery_date | datetime | Y |  |  |
| 15 | user_def1 | nvarchar(50) | Y |  |  |
| 16 | user_def2 | nvarchar(50) | Y |  |  |
| 17 | user_def3 | nvarchar(50) | Y |  |  |
| 18 | user_def4 | nvarchar(50) | Y |  |  |
| 19 | user_def5 | nvarchar(50) | Y |  |  |
| 20 | user_def6 | nvarchar(50) | Y |  |  |
| 21 | user_def7 | float | Y |  |  |
| 22 | user_def8 | float | Y |  |  |
| 23 | user_def9 | datetime | Y |  |  |
| 24 | user_def10 | datetime | Y |  |  |
| 25 | insert_date | datetime | Y |  | DEFAULT (getdate()) |
| 26 | create_date | datetime | N |  |  |
| 27 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM') |
| 28 | host_source | nvarchar(100) | Y |  |  |
| 29 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_inbound_order | NONCLUSTERED | PK | inbound_order_id |  | 0/0/0/0 |

<a id="t_host_wms_inbound_order_comment"></a>
#### t_host_wms_inbound_order_comment

Rows: **0** · Size: 0 KB · Created: 2020-07-31 10:17:19 · Modified: 2024-10-29 11:27:48 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | inbound_order_comment_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | record_type | nvarchar(10) | N |  | DEFAULT (N'DETAIL') |
| 4 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 5 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 6 | order_number | nvarchar(50) | N |  |  |
| 7 | comment_type | nvarchar(50) | N |  |  |
| 8 | comment | nvarchar(100) | N |  |  |
| 9 | sequence | int | N |  |  |
| 10 | insert_date | datetime | Y |  |  |
| 11 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 12 | create_by | nvarchar(25) | N |  |  |
| 13 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_host_wms_inbound_comment | NONCLUSTERED | PK | inbound_order_comment_id |  | 0/0/0/0 |

<a id="t_host_wms_inbound_order_detail"></a>
#### t_host_wms_inbound_order_detail

Rows: **0** · Size: 0 KB · Created: 2020-07-31 10:14:00 · Modified: 2024-10-29 11:27:47 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | inbound_order_detail_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  |  |
| 3 | record_type | nvarchar(10) | N |  | DEFAULT (N'DETAIL') |
| 4 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 5 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 6 | wh_id | nvarchar(25) | Y |  |  |
| 7 | owner_id | nvarchar(40) | N |  | DEFAULT (N'KOLAO') |
| 8 | order_number | nvarchar(50) | N |  |  |
| 9 | line_number | nvarchar(10) | N |  |  |
| 10 | item_number | nvarchar(50) | N |  |  |
| 11 | order_quantity | float | N |  |  |
| 12 | uom | nvarchar(20) | N |  |  |
| 13 | lot_number | nvarchar(50) | Y |  |  |
| 14 | expiry_date | datetime | Y |  |  |
| 15 | serial_number | nvarchar(50) | Y |  |  |
| 16 | default_item_status | nvarchar(40) | Y |  |  |
| 17 | over_receipt_percentage | float | Y |  |  |
| 18 | supplier_item_number | nvarchar(50) | Y |  |  |
| 19 | lpn | nvarchar(25) | Y |  |  |
| 20 | is_used | nvarchar(1) | Y |  |  |
| 21 | price | float | Y |  |  |
| 22 | user_def1 | nvarchar(50) | Y |  |  |
| 23 | user_def2 | nvarchar(50) | Y |  |  |
| 24 | user_def3 | nvarchar(50) | Y |  |  |
| 25 | user_def4 | nvarchar(50) | Y |  |  |
| 26 | user_def5 | nvarchar(50) | Y |  |  |
| 27 | user_def6 | nvarchar(50) | Y |  |  |
| 28 | user_def7 | float | Y |  |  |
| 29 | user_def8 | float | Y |  |  |
| 30 | user_def9 | datetime | Y |  |  |
| 31 | user_def10 | datetime | Y |  |  |
| 32 | attribute1 | nvarchar(100) | Y |  |  |
| 33 | attribute2 | nvarchar(100) | Y |  |  |
| 34 | attribute3 | nvarchar(100) | Y |  |  |
| 35 | attribute4 | nvarchar(100) | Y |  |  |
| 36 | attribute5 | nvarchar(100) | Y |  |  |
| 37 | insert_date | datetime | Y |  | DEFAULT (getdate()) |
| 38 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 39 | create_by | nvarchar(25) | N |  | DEFAULT (N'HostMgr') |
| 40 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_inbound_order_detail | NONCLUSTERED | PK | inbound_order_detail_id |  | 0/0/0/0 |

<a id="t_host_wms_interface_detail"></a>
#### t_host_wms_interface_detail

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:51:31 · Modified: 2024-10-29 11:27:44 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | record_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | interface_id | nvarchar(20) | N | FK→t_host_wms_interface_header.interface_id |  |
| 3 | pstng_date | nvarchar(10) | Y |  | format : yyyy-MM-dd |
| 4 | doc_date | nvarchar(10) | Y |  |  |
| 5 | move_type | nvarchar(3) | Y |  |  |
| 6 | ref_doc_no | nvarchar(20) | Y |  |  |
| 7 | header_text | nvarchar(25) | Y |  |  |
| 8 | gm_code | nvarchar(2) | Y |  |  |
| 9 | po_item | nvarchar(10) | Y |  |  |
| 10 | po_number | nvarchar(20) | Y |  |  |
| 11 | line_number | nvarchar(10) | Y |  |  |
| 12 | material | nvarchar(18) | Y |  |  |
| 13 | plant | nvarchar(4) | Y |  | Sent Warehouse Group |
| 14 | stge_loc | nvarchar(4) | Y |  | Sent Warehouse ID |
| 15 | entry_qnt | float | Y |  |  |
| 16 | entry_uom | nvarchar(10) | Y |  |  |
| 17 | mvt_ind | nvarchar(1) | Y |  |  |
| 18 | quantity | float | Y |  |  |
| 19 | base_uom | nvarchar(10) | Y |  |  |
| 20 | costcenter | nvarchar(10) | Y |  |  |
| 21 | orderid | nvarchar(20) | Y |  |  |
| 22 | batch | nvarchar(10) | Y |  |  |
| 23 | move_mat | nvarchar(18) | Y |  |  |
| 24 | move_plant | nvarchar(4) | Y |  | Destination Warehouse Group |
| 25 | move_stloc | nvarchar(4) | Y |  | Destination Warehouse ID |
| 26 | move_batch | nvarchar(10) | Y |  |  |
| 27 | shipping_point | nvarchar(50) | Y |  |  |
| 28 | delivery_date | nvarchar(10) | Y |  |  |
| 29 | sale_order | nvarchar(20) | Y |  |  |
| 30 | actual_gi_date | nvarchar(10) | Y |  |  |
| 31 | gl_account | nvarchar(10) | Y |  | G/L account number |
| 32 | goods_recipient | nvarchar(12) | Y |  | Goods recipient |
| 33 | pd_dat | varchar(10) | Y |  | Date of production of the batch DD.MM.YYYY |
| 34 | reason_for_movement | varchar(4) | Y |  | reason for movement |
| 35 | text | nvarchar(50) | Y |  |  |
| 36 | customer | nvarchar(10) | Y |  |  |
| 37 | g_recip | nvarchar(12) | Y |  |  |
| 38 | processing_status | nvarchar(10) | Y |  | DEFAULT (N'PENDING') |
| 39 | material_document | nvarchar(10) | Y |  |  |
| 40 | doc_year | nvarchar(4) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_host_wms_interface_detail | NONCLUSTERED | PK | record_id |  | 0/0/0/0 |

<a id="t_host_wms_interface_header"></a>
#### t_host_wms_interface_header

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:51:27 · Modified: 2024-10-29 11:27:44 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | interface_id | nvarchar(20) | N | PK |  |
| 2 | parent_interface_id | uniqueidentifier | Y |  |  |
| 3 | wh_id | nvarchar(25) | Y |  |  |
| 4 | order_type | nvarchar(50) | Y |  |  |
| 5 | wms_order_no | nvarchar(50) | Y |  |  |
| 6 | move_type | nvarchar(3) | Y |  |  |
| 7 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING'); PENDING, READ, UPDATE |
| 8 | result_status | nvarchar(10) | Y |  | COMPLETED, ERROR |
| 9 | material_document | nvarchar(10) | Y |  |  |
| 10 | doc_year | nvarchar(4) | Y |  |  |
| 11 | delivery_number | nvarchar(20) | Y |  |  |
| 12 | gr_number | nvarchar(50) | Y |  |  |
| 13 | gi_number | nvarchar(50) | Y |  |  |
| 14 | host_message | nvarchar(1000) | Y |  |  |
| 15 | resend_from_interface_id | nvarchar(20) | Y |  |  |
| 16 | user_id | nvarchar(25) | N |  |  |
| 17 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 18 | count_rows_detail_to_send | int | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_host_wms_interface_header | NONCLUSTERED | PK | interface_id |  | 0/0/0/0 |

Referenced by: `t_host_wms_interface_detail`(interface_id)

<a id="t_host_wms_item_bom"></a>
#### t_host_wms_item_bom

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:41:53 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | host_bom_id | uniqueidentifier | N | PK | DEFAULT (N'newid()') |
| 2 | host_record_id | varchar(40) | N |  |  |
| 3 | record_type | nvarchar(10) | N |  |  |
| 4 | processing_code | nvarchar(40) | N |  |  |
| 5 | processing_status | nvarchar(40) | N |  |  |
| 6 | owner_code | nvarchar(40) | N |  |  |
| 7 | wh_id | nvarchar(25) | N |  |  |
| 8 | bom_item_number | nvarchar(50) | N |  |  |
| 9 | bom_desc | nvarchar(255) | Y |  |  |
| 10 | uom | nvarchar(20) | N |  |  |
| 11 | is_bom_item | nvarchar(3) | N |  |  |
| 12 | user_def1 | nvarchar(50) | Y |  |  |
| 13 | is_active | nvarchar(3) | N |  |  |
| 14 | create_by | nvarchar(25) | N |  |  |
| 15 | create_date | datetime | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_wms_item_bom | CLUSTERED | PK | host_bom_id |  | 0/0/0/0 |

<a id="t_host_wms_item_bom_detail"></a>
#### t_host_wms_item_bom_detail

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:41:45 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | bom_detail_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  |  |
| 3 | record_type | nvarchar(10) | N |  |  |
| 4 | processing_code | nvarchar(40) | N |  |  |
| 5 | processing_status | nvarchar(40) | N |  |  |
| 6 | wh_id | nvarchar(25) | N |  |  |
| 7 | owner_code | nvarchar(40) | N |  |  |
| 8 | bom_item_number | nvarchar(50) | N |  |  |
| 9 | line_no | varchar(10) | N |  |  |
| 10 | item_number | nvarchar(50) | N |  |  |
| 11 | description | nvarchar(255) | Y |  |  |
| 12 | quantity | float | Y |  |  |
| 13 | uom | nvarchar(20) | N |  |  |
| 14 | create_by | nvarchar(25) | N |  |  |
| 15 | create_date | datetime | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_wms_item_bom_detail | CLUSTERED | PK | bom_detail_id |  | 0/0/0/0 |

<a id="t_host_wms_item_crossref"></a>
#### t_host_wms_item_crossref

Rows: **0** · Size: 0 KB · Created: 2020-07-31 10:09:07 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | host_alternate_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | record_type | nvarchar(10) | N |  | DEFAULT (N'CROSSREF') |
| 4 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 5 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 6 | item_number | nvarchar(50) | N |  |  |
| 7 | owner_id | nvarchar(40) | N |  |  |
| 8 | alternate_item_number | nvarchar(40) | Y |  |  |
| 9 | is_active | nvarchar(3) | Y |  | DEFAULT (N'YES') |
| 10 | create_date | datetime | Y |  | DEFAULT (getdate()) |
| 11 | create_by | nvarchar(25) | Y |  | DEFAULT (getdate()) |
| 12 | rowversion | timestamp | Y |  |  |
| 13 | uom | nvarchar(20) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_item_crossref | NONCLUSTERED | PK | host_alternate_id |  | 0/0/0/0 |

<a id="t_host_wms_item_master"></a>
#### t_host_wms_item_master

Rows: **460** · Size: 464 KB · Created: 2021-10-19 09:32:31 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_master_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | record_type | nvarchar(10) | N |  | DEFAULT (N'MASTER') |
| 4 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 5 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 6 | owner_id | nvarchar(40) | N |  | DEFAULT (N'KOLAO') |
| 7 | wh_id | nvarchar(25) | Y |  |  |
| 8 | item_category | nvarchar(50) | Y |  |  |
| 9 | item_number | nvarchar(50) | N |  |  |
| 10 | description | nvarchar(200) | Y |  |  |
| 11 | lot_control | nvarchar(10) | N |  | DEFAULT (N'NONE') |
| 12 | sn_control | nvarchar(10) | N |  | DEFAULT (N'NONE') |
| 13 | expiry_date_control | nvarchar(10) | N |  | DEFAULT (N'NONE') |
| 14 | attribute1_control | nvarchar(10) | Y |  |  |
| 15 | attribute2_control | nvarchar(10) | Y |  |  |
| 16 | attribute3_control | nvarchar(10) | Y |  |  |
| 17 | attribute4_control | nvarchar(10) | Y |  |  |
| 18 | attribute5_control | nvarchar(10) | Y |  |  |
| 19 | days_to_expire | int | Y |  |  |
| 20 | fifo_window | int | Y |  |  |
| 21 | wh_reorder_point | float | Y |  |  |
| 22 | wh_reorder_qty | float | Y |  |  |
| 23 | cost | float | Y |  |  |
| 24 | price | float | Y |  |  |
| 25 | dg_code | nvarchar(50) | Y |  |  |
| 26 | inventory_type | nvarchar(20) | Y |  |  |
| 27 | is_kit | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 28 | is_bom | nvarchar(3) | N |  | DEFAULT (N'NO'); Valid values are : YES, NO |
| 29 | model | nvarchar(50) | Y |  |  |
| 30 | style | nvarchar(30) | Y |  |  |
| 31 | color | nvarchar(30) | Y |  |  |
| 32 | size | nvarchar(30) | Y |  |  |
| 33 | grade | nvarchar(30) | Y |  |  |
| 34 | coo | nvarchar(30) | Y |  |  |
| 35 | min | float | Y |  |  |
| 36 | max | float | Y |  |  |
| 37 | is_active | nvarchar(3) | Y |  |  |
| 38 | user_def1 | nvarchar(50) | Y |  |  |
| 39 | user_def2 | nvarchar(50) | Y |  |  |
| 40 | user_def3 | nvarchar(50) | Y |  |  |
| 41 | user_def4 | nvarchar(50) | Y |  |  |
| 42 | user_def5 | nvarchar(50) | Y |  |  |
| 43 | user_def6 | nvarchar(50) | Y |  |  |
| 44 | user_def7 | float | Y |  |  |
| 45 | user_def8 | float | Y |  |  |
| 46 | user_def9 | datetime | Y |  |  |
| 47 | user_def10 | datetime | Y |  |  |
| 48 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 49 | create_by | nvarchar(25) | N |  |  |
| 50 | host_source | nvarchar(100) | Y |  |  |
| 51 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_item_master | NONCLUSTERED | PK | item_master_id |  | 1/0/0/0 |

<a id="t_host_wms_item_uom"></a>
#### t_host_wms_item_uom

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:41:39 · Modified: 2024-10-29 11:27:48 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | uom_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | record_type | nvarchar(10) | N |  | DEFAULT (N'UOM') |
| 4 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 5 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 6 | item_number | nvarchar(50) | N |  |  |
| 7 | owner_id | nvarchar(40) | N |  |  |
| 8 | uom | nvarchar(20) | N |  |  |
| 9 | conversion_factor | float | N |  |  |
| 10 | picking_uom | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 11 | shipping_uom | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 12 | display_ti_hi | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 13 | ti_hi_unit_per_layer | float | Y |  |  |
| 14 | ti_hi_layers_per_uom | float | Y |  |  |
| 15 | gtin | nvarchar(10) | Y |  |  |
| 16 | length | float | Y |  | DEFAULT ((1)) |
| 17 | width | float | Y |  | DEFAULT ((1)) |
| 18 | height | float | Y |  | DEFAULT ((1)) |
| 19 | weight | float | Y |  | DEFAULT ((1)) |
| 20 | primary_uom | nvarchar(3) | Y |  | DEFAULT (N'NO') |
| 21 | uom_prompt | nvarchar(40) | Y |  |  |
| 22 | picking_class | nvarchar(40) | Y |  |  |
| 23 | putaway_class | nvarchar(40) | Y |  |  |
| 24 | sequence | int | Y |  | DEFAULT ((1)) |
| 25 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES') |
| 26 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 27 | create_by | nvarchar(25) | N |  |  |
| 28 | rowversion | timestamp | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_item_uom | NONCLUSTERED | PK | uom_id |  | 0/0/0/0 |

<a id="t_host_wms_location"></a>
#### t_host_wms_location

Rows: **0** · Size: 0 KB · Created: 2020-05-12 10:02:26 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | location_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 3 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 4 | warehouse_id | nvarchar(50) | N | PK |  |
| 5 | zone | nvarchar(50) | Y |  |  |
| 6 | location | nvarchar(50) | N |  |  |
| 7 | description | nvarchar(200) | Y |  |  |
| 8 | loc_type | nvarchar(20) | N |  | DOOR – Door, FORK – Forklift, PD – Pickup & Delivery, PICK – Pick, PACK – Pack, QC – Quality Control/Damage, RSTG – Receipt Staging, STAGE – Staging  |
| 9 | lpn_controlled | nvarchar(3) | N |  | DEFAULT ('YES') |
| 10 | pick_area_id | varchar(40) | Y |  |  |
| 11 | length | float | Y |  | Length of the location. |
| 12 | width | float | Y |  | Width of the location. |
| 13 | height | float | Y |  | Height of the location. |
| 14 | gross_weight | float | Y |  |  |
| 15 | capacity_qty | float | Y |  |  |
| 16 | mix_owners | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 17 | mix_status | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 18 | mix_items | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 19 | mix_lot | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 20 | mix_expiry_dates | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 21 | putaway_sequence | int | Y |  | DEFAULT ((1)) |
| 22 | pick_sequence | int | Y |  | DEFAULT ((1)) |
| 23 | override_receive_date | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 24 | is_active | nvarchar(3) | N |  | DEFAULT (N'YES'); Valid values are : YES : Active,  NO : InActive |
| 25 | error_message | nvarchar(100) | Y |  |  |
| 26 | create_date | datetime | N |  | DEFAULT (getdate()); Date and Time the record was created |
| 27 | create_by | nvarchar(25) | Y |  | User ID of the person that create the record. |
| 28 | x_cordinate | float | Y |  |  |
| 29 | y_cordinate | float | Y |  |  |
| 30 | location_level | nvarchar(10) | Y |  |  |
| 31 | mix_attribute1 | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 32 | mix_attribute2 | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 33 | mix_attribute3 | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 34 | mix_attribute4 | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 35 | mix_attribute5 | nvarchar(3) | N |  | DEFAULT (N'NO') |
| 36 | erp_location | nvarchar(100) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_wms_location_1 | CLUSTERED | PK | location_id,warehouse_id |  | 0/0/0/0 |

<a id="t_host_wms_purchase"></a>
#### t_host_wms_purchase

Rows: **0** · Size: 0 KB · Created: 2020-05-12 10:02:42 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | purchase_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  |  |
| 3 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 4 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 5 | purchase_number | nvarchar(50) | N |  |  |
| 6 | item_number | nvarchar(50) | N |  |  |
| 7 | purchase_qty | float | Y |  |  |
| 8 | purchase_uom | nvarchar(50) | Y |  |  |
| 9 | required_date | datetime | Y |  |  |
| 10 | requisitioner | nvarchar(50) | Y |  |  |
| 11 | create_by | nvarchar(25) | N |  | DEFAULT (N'SYSTEM') |
| 12 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 13 | interface_complete_date | datetime | Y |  |  |
| 14 | ref_id | varchar(40) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_wms_purchase | CLUSTERED | PK | purchase_id |  | 0/0/0/0 |

<a id="t_host_wms_receipt_conf_detail_export"></a>
#### t_host_wms_receipt_conf_detail_export

Rows: **33** · Size: 200 KB · Created: 2022-08-09 17:20:10 · Modified: 2024-10-29 11:27:45

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | receipt_detail_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | receipt_id | varchar(40) | N | FK→t_host_wms_receipt_conf_header_export.receipt_id |  |
| 3 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 4 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 5 | wh_id | nvarchar(25) | N |  |  |
| 6 | owner_id | nvarchar(40) | N |  |  |
| 7 | inbound_order_number | nvarchar(50) | N |  |  |
| 8 | line_number | nvarchar(10) | Y |  |  |
| 9 | item_number | nvarchar(50) | Y |  |  |
| 10 | lot_number | nvarchar(50) | Y |  |  |
| 11 | expiry_date | nvarchar(8) | Y |  |  |
| 12 | serial_number | nvarchar(50) | Y |  |  |
| 13 | uom | nvarchar(10) | Y |  |  |
| 14 | qty_received | float | Y |  |  |
| 15 | receipt_item_status | nvarchar(40) | Y |  |  |
| 16 | mfg_date | date | Y |  |  |
| 17 | receive_date | date | Y |  |  |
| 18 | lpn | nvarchar(25) | Y |  |  |
| 19 | parent_lpn | nvarchar(25) | Y |  |  |
| 20 | location | nvarchar(50) | Y |  |  |
| 21 | user_def1 | nvarchar(50) | Y |  |  |
| 22 | user_def2 | nvarchar(50) | Y |  |  |
| 23 | user_def3 | nvarchar(50) | Y |  |  |
| 24 | user_def4 | nvarchar(50) | Y |  |  |
| 25 | user_def5 | nvarchar(50) | Y |  |  |
| 26 | user_def6 | nvarchar(50) | Y |  |  |
| 27 | user_def7 | float | Y |  |  |
| 28 | user_def8 | float | Y |  |  |
| 29 | user_def9 | datetime | Y |  |  |
| 30 | user_def10 | datetime | Y |  |  |
| 31 | attribute1 | nvarchar(100) | Y |  |  |
| 32 | attribute2 | nvarchar(100) | Y |  |  |
| 33 | attribute3 | nvarchar(100) | Y |  |  |
| 34 | attribute4 | nvarchar(100) | Y |  |  |
| 35 | attribute5 | nvarchar(100) | Y |  |  |
| 36 | create_by | nvarchar(25) | N |  |  |
| 37 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 38 | rowversion | timestamp | N |  |  |
| 39 | qty_Damaged | float | Y |  |  |
| 40 | inf_datetime | datetime | Y |  |  |
| 41 | lims_processing_status | nvarchar(40) | Y |  | DEFAULT (N'PENDING') |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_wms_receipt_conf_detail_export | CLUSTERED | PK | receipt_detail_id |  | 9/2/0/11 |

<a id="t_host_wms_receipt_conf_header_export"></a>
#### t_host_wms_receipt_conf_header_export

Rows: **31** · Size: 200 KB · Created: 2020-05-12 10:03:16 · Modified: 2024-10-29 11:27:46

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | receipt_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 3 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 4 | wh_id | nvarchar(25) | N |  |  |
| 5 | owner_code | varchar(40) | N |  |  |
| 6 | order_type | nvarchar(30) | Y |  |  |
| 7 | supplier_code | nvarchar(40) | Y |  |  |
| 8 | inbound_order_number | nvarchar(50) | N |  |  |
| 9 | reference_number | nvarchar(50) | Y |  |  |
| 10 | close_date | datetime | Y |  | DEFAULT (getdate()) |
| 11 | order_status | nvarchar(10) | Y |  |  |
| 12 | user_def1 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 13 | user_def2 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 14 | user_def3 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 15 | user_def4 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 16 | user_def5 | nvarchar(50) | Y |  | User Defined Field for holding numeric information. |
| 17 | user_def6 | nvarchar(50) | Y |  | User Defined Field for holding numeric information. |
| 18 | user_def7 | float | Y |  | User Defined Field for holding datetime information. |
| 19 | user_def8 | float | Y |  |  |
| 20 | user_def9 | datetime | Y |  |  |
| 21 | user_def10 | datetime | Y |  | User Defined Field for holding datetime information. |
| 22 | create_by | nvarchar(25) | N |  |  |
| 23 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 24 | rowversion | timestamp | N |  |  |
| 25 | file_name_export | nvarchar(100) | Y |  |  |
| 26 | export_ref_id | varchar(40) | Y |  |  |
| 27 | error_msg | nvarchar(255) | Y |  |  |
| 28 | inf_datetime | datetime | Y |  |  |
| 29 | lims_processing_status | nvarchar(40) | Y |  | DEFAULT (N'PENDING') |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_wms_receipt_conf_header_export | CLUSTERED | PK | receipt_id |  | 0/0/0/0 |

Referenced by: `t_host_wms_receipt_conf_detail_export`(receipt_id)

<a id="t_host_wms_receipt_export"></a>
#### t_host_wms_receipt_export

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:41:11 · Modified: 2024-10-29 11:27:47 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | host_receipt_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | tran_code | nvarchar(40) | N |  |  |
| 3 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 4 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 5 | wh_id | nvarchar(25) | N |  |  |
| 6 | owner_id | nvarchar(40) | N |  |  |
| 7 | supplier_code | nvarchar(50) | Y |  |  |
| 8 | order_number | nvarchar(50) | N |  |  |
| 9 | reference_number | nvarchar(50) | Y |  |  |
| 10 | order_status | nvarchar(10) | N |  | DEFAULT (N'OPEN') |
| 11 | item_number | nvarchar(50) | N |  |  |
| 12 | line_number | nvarchar(5) | N |  |  |
| 13 | lot_number | nvarchar(50) | Y |  |  |
| 14 | expiry_date | datetime | Y |  |  |
| 15 | serial_number | nvarchar(50) | Y |  |  |
| 16 | uom | nvarchar(20) | N |  |  |
| 17 | quantity | float | N |  | DEFAULT ((0)) |
| 18 | quantity_damaged | float | Y |  | DEFAULT ((0)) |
| 19 | receipt_date | datetime | N |  |  |
| 20 | lpn | nvarchar(25) | Y |  |  |
| 21 | pack_slip_number | nvarchar(25) | Y |  |  |
| 22 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 23 | create_by | nvarchar(25) | N |  |  |
| 24 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_receipt_export | NONCLUSTERED | PK | host_receipt_id |  | 0/0/0/0 |

<a id="t_host_wms_ship_conf_detail_export"></a>
#### t_host_wms_ship_conf_detail_export

Rows: **0** · Size: 0 KB · Created: 2020-07-31 10:59:49 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | host_shipment_detail_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | host_shipment_id | varchar(40) | N |  |  |
| 3 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 4 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 5 | wh_id | nvarchar(25) | N |  |  |
| 6 | owner_id | nvarchar(40) | N |  |  |
| 7 | order_number | nvarchar(50) | N |  |  |
| 8 | line_number | nvarchar(10) | N |  |  |
| 9 | item_number | nvarchar(50) | N |  |  |
| 10 | lot_number | nvarchar(50) | Y |  |  |
| 11 | expiry_date | datetime | Y |  |  |
| 12 | serial_number | nvarchar(50) | Y |  |  |
| 13 | uom | nvarchar(20) | N |  |  |
| 14 | order_quantity | float | N |  |  |
| 15 | quantity | float | N |  |  |
| 16 | short_quantity | float | N |  |  |
| 17 | status | nvarchar(10) | Y |  |  |
| 18 | reason_code | nvarchar(20) | Y |  |  |
| 19 | lpn | nvarchar(25) | Y |  |  |
| 20 | location | nvarchar(50) | Y |  |  |
| 21 | user_id | nvarchar(25) | Y |  |  |
| 22 | price | float | Y |  |  |
| 23 | user_def1 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 24 | user_def2 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 25 | user_def3 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 26 | user_def4 | nvarchar(50) | Y |  | User Defined Field for holding text information. |
| 27 | user_def5 | nvarchar(50) | Y |  | User Defined Field for holding numeric information. |
| 28 | user_def6 | nvarchar(50) | Y |  | User Defined Field for holding numeric information. |
| 29 | user_def7 | float | Y |  | User Defined Field for holding datetime information. |
| 30 | user_def8 | float | Y |  |  |
| 31 | user_def9 | datetime | Y |  |  |
| 32 | user_def10 | datetime | Y |  | User Defined Field for holding datetime information. |
| 33 | attribute1 | nvarchar(100) | Y |  |  |
| 34 | attribute2 | nvarchar(100) | Y |  |  |
| 35 | attribute3 | nvarchar(100) | Y |  |  |
| 36 | attribute4 | nvarchar(100) | Y |  |  |
| 37 | attribute5 | nvarchar(100) | Y |  |  |
| 38 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 39 | create_by | nvarchar(25) | N |  |  |
| 40 | rowversion | timestamp | N |  |  |
| 41 | interface_plan_uom | nvarchar(40) | Y |  |  |
| 42 | interface_quantity | float | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_ship_conf_detail_export | NONCLUSTERED | PK | host_shipment_detail_id |  | 0/0/0/0 |

<a id="t_host_wms_ship_conf_header_export"></a>
#### t_host_wms_ship_conf_header_export

Rows: **0** · Size: 0 KB · Created: 2020-07-31 10:55:30 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | host_shipment_id | varchar(40) | N | PK |  |
| 2 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 3 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 4 | wh_id | nvarchar(25) | N |  |  |
| 5 | customer_id | nvarchar(50) | N |  | DEFAULT ('') |
| 6 | owner_id | nvarchar(40) | N |  |  |
| 7 | order_number | nvarchar(50) | N |  |  |
| 8 | order_status | nvarchar(10) | N |  |  |
| 9 | order_type | nvarchar(30) | Y |  |  |
| 10 | department | nvarchar(50) | Y |  |  |
| 11 | tracking_number | nvarchar(50) | Y |  |  |
| 12 | ship_date_actual | datetime | N |  | DEFAULT (getdate()) |
| 13 | delivery_date_plan | datetime | Y |  |  |
| 14 | container_number | nvarchar(50) | Y |  |  |
| 15 | seal_number | nvarchar(50) | Y |  |  |
| 16 | trailer_number | nvarchar(50) | Y |  |  |
| 17 | carrier_code | nvarchar(50) | Y |  |  |
| 18 | equipment_type | nvarchar(50) | Y |  |  |
| 19 | cdl_license | nvarchar(50) | Y |  |  |
| 20 | ship_to_code | nvarchar(40) | Y |  |  |
| 21 | ship_to_name | nvarchar(200) | Y |  |  |
| 22 | ship_to_address_line_1 | nvarchar(300) | Y |  |  |
| 23 | ship_to_address_line_2 | nvarchar(300) | Y |  |  |
| 24 | ship_to_address_line_3 | nvarchar(300) | Y |  |  |
| 25 | ship_to_city | nvarchar(100) | Y |  |  |
| 26 | ship_to_province | nvarchar(100) | Y |  |  |
| 27 | ship_to_postal_code | nvarchar(50) | Y |  |  |
| 28 | ship_to_country | nvarchar(5) | Y |  |  |
| 29 | ship_to_country_name | nvarchar(100) | Y |  |  |
| 30 | ship_to_contact_name | nvarchar(255) | Y |  |  |
| 31 | ship_to_phone_number | nvarchar(50) | Y |  |  |
| 32 | bill_to_code | nvarchar(40) | Y |  |  |
| 33 | bill_to_name | nvarchar(200) | Y |  |  |
| 34 | bill_to_address_line_1 | nvarchar(300) | Y |  |  |
| 35 | bill_to_address_line_2 | nvarchar(300) | Y |  |  |
| 36 | bill_to_address_line_3 | nvarchar(300) | Y |  |  |
| 37 | bill_to_city | nvarchar(100) | Y |  |  |
| 38 | bill_to_province | nvarchar(100) | Y |  |  |
| 39 | bill_to_postal_code | nvarchar(50) | Y |  |  |
| 40 | bill_to_country | nvarchar(5) | Y |  |  |
| 41 | bill_to_country_name | nvarchar(100) | Y |  |  |
| 42 | bill_to_contact_name | nvarchar(50) | Y |  |  |
| 43 | bill_to_phone_number | nvarchar(50) | Y |  |  |
| 44 | user_def1 | nvarchar(255) | Y |  | User Defined Field for holding text information. |
| 45 | user_def2 | nvarchar(2000) | Y |  | User Defined Field for holding text information. |
| 46 | user_def3 | nvarchar(2000) | Y |  | User Defined Field for holding text information. |
| 47 | user_def4 | nvarchar(255) | Y |  | User Defined Field for holding text information. |
| 48 | user_def5 | nvarchar(255) | Y |  | User Defined Field for holding numeric information. |
| 49 | user_def6 | nvarchar(255) | Y |  | User Defined Field for holding numeric information. |
| 50 | user_def7 | float | Y |  | User Defined Field for holding datetime information. |
| 51 | user_def8 | float | Y |  |  |
| 52 | user_def9 | datetime | Y |  |  |
| 53 | user_def10 | datetime | Y |  | User Defined Field for holding datetime information. |
| 54 | user_id | nvarchar(25) | N |  |  |
| 55 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 56 | create_by | nvarchar(25) | N |  |  |
| 57 | rowversion | timestamp | N |  |  |
| 58 | file_name_export | nvarchar(100) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_ship_conf_header_export | NONCLUSTERED | PK | host_shipment_id |  | 0/0/0/0 |

<a id="t_host_wms_supplier"></a>
#### t_host_wms_supplier

Rows: **0** · Size: 0 KB · Created: 2020-07-31 10:32:22 · Modified: 2024-10-29 11:27:48 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | supplier_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 4 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 5 | wh_id | nvarchar(25) | Y |  |  |
| 6 | owner_id | nvarchar(40) | N |  | DEFAULT ('') |
| 7 | supplier_code | nvarchar(40) | N |  |  |
| 8 | name | nvarchar(200) | Y |  |  |
| 9 | description | nvarchar(200) | Y |  |  |
| 10 | addr_line_1 | nvarchar(300) | Y |  |  |
| 11 | addr_line_2 | nvarchar(300) | Y |  |  |
| 12 | addr_line_3 | nvarchar(300) | Y |  |  |
| 13 | city | nvarchar(100) | Y |  |  |
| 14 | province | nvarchar(100) | Y |  |  |
| 15 | postal_code | nvarchar(50) | Y |  |  |
| 16 | country_code | nvarchar(10) | Y |  |  |
| 17 | country_name | nvarchar(100) | Y |  |  |
| 18 | phone | nvarchar(50) | Y |  |  |
| 19 | fax | nvarchar(50) | Y |  |  |
| 20 | email | nvarchar(200) | Y |  |  |
| 21 | contact | nvarchar(200) | Y |  |  |
| 22 | category | nvarchar(50) | Y |  |  |
| 23 | priority | nvarchar(10) | Y |  |  |
| 24 | is_active | nvarchar(3) | Y |  | DEFAULT (N'YES') |
| 25 | user_def1 | nvarchar(50) | Y |  |  |
| 26 | user_def2 | nvarchar(50) | Y |  |  |
| 27 | user_def3 | nvarchar(50) | Y |  |  |
| 28 | user_def4 | nvarchar(50) | Y |  |  |
| 29 | user_def5 | nvarchar(50) | Y |  |  |
| 30 | user_def6 | nvarchar(50) | Y |  |  |
| 31 | user_def7 | float | Y |  |  |
| 32 | user_def8 | float | Y |  |  |
| 33 | user_def9 | datetime | Y |  |  |
| 34 | user_def10 | datetime | Y |  |  |
| 35 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 36 | create_by | nvarchar(25) | N |  |  |
| 37 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_supplier | NONCLUSTERED | PK | supplier_id |  | 0/0/0/0 |

<a id="t_host_wms_trans_export"></a>
#### t_host_wms_trans_export

Rows: **14** · Size: 208 KB · Created: 2020-09-18 11:51:36 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | record_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  |  |
| 3 | processing_code | nvarchar(40) | N |  | DEFAULT ('ADD') |
| 4 | processing_status | nvarchar(40) | N |  | DEFAULT ('PENDING') |
| 5 | app_id | varchar(40) | N |  |  |
| 6 | app_name | nvarchar(100) | N |  |  |
| 7 | tran_type | nvarchar(20) | N |  |  |
| 8 | sub_tran_type | nvarchar(20) | N |  |  |
| 9 | description | nvarchar(100) | Y |  |  |
| 10 | start_tran_datetime | datetime | N |  |  |
| 11 | end_tran_datetime | datetime | Y |  |  |
| 12 | warehouse | nvarchar(25) | N |  |  |
| 13 | to_warehouse | nvarchar(25) | Y |  |  |
| 14 | location | nvarchar(50) | Y |  |  |
| 15 | to_location | nvarchar(50) | Y |  |  |
| 16 | owner | nvarchar(50) | Y |  |  |
| 17 | to_owner | nvarchar(50) | Y |  |  |
| 18 | item_number | nvarchar(50) | Y |  |  |
| 19 | quantity | float | N |  |  |
| 20 | quantity_uom | nvarchar(20) | Y |  |  |
| 21 | after_quantity | float | Y |  |  |
| 22 | after_quantity_uom | nvarchar(20) | Y |  |  |
| 23 | lot_number | nvarchar(50) | Y |  |  |
| 24 | after_lot_number | nvarchar(50) | Y |  |  |
| 25 | expiry_date | datetime | Y |  |  |
| 26 | after_expiry_date | datetime | Y |  |  |
| 27 | serial_number | nvarchar(50) | Y |  |  |
| 28 | attribute1 | nvarchar(100) | Y |  |  |
| 29 | after_attribute1 | nvarchar(100) | Y |  |  |
| 30 | attribute2 | nvarchar(100) | Y |  |  |
| 31 | after_attribute2 | nvarchar(100) | Y |  |  |
| 32 | attribute3 | nvarchar(100) | Y |  |  |
| 33 | after_attribute3 | nvarchar(100) | Y |  |  |
| 34 | attribute4 | nvarchar(100) | Y |  |  |
| 35 | after_attribute4 | nvarchar(100) | Y |  |  |
| 36 | attribute5 | nvarchar(100) | Y |  |  |
| 37 | after_attribute5 | nvarchar(100) | Y |  |  |
| 38 | user_id | nvarchar(25) | Y |  |  |
| 39 | reference_number | nvarchar(50) | Y |  |  |
| 40 | control_number | nvarchar(50) | Y |  |  |
| 41 | lpn | nvarchar(25) | Y |  |  |
| 42 | after_lpn | nvarchar(25) | Y |  |  |
| 43 | status | nvarchar(50) | Y |  |  |
| 44 | after_status | nvarchar(50) | Y |  |  |
| 45 | zone | nvarchar(50) | Y |  |  |
| 46 | order_number | nvarchar(40) | Y |  |  |
| 47 | line_number | nvarchar(10) | Y |  |  |
| 48 | control_value_1 | nvarchar(100) | Y |  |  |
| 49 | control_value_2 | nvarchar(100) | Y |  |  |
| 50 | reason_code | nvarchar(20) | Y |  |  |
| 51 | receive_date | date | Y |  |  |
| 52 | mfg_date | date | Y |  |  |
| 53 | user_def1 | nvarchar(100) | Y |  |  |
| 54 | user_def2 | nvarchar(2000) | Y |  |  |
| 55 | user_def3 | nvarchar(2000) | Y |  |  |
| 56 | user_def4 | nvarchar(100) | Y |  |  |
| 57 | user_def5 | nvarchar(100) | Y |  |  |
| 58 | user_def6 | nvarchar(100) | Y |  |  |
| 59 | user_def7 | float | Y |  |  |
| 60 | user_def8 | float | Y |  |  |
| 61 | user_def9 | datetime | Y |  |  |
| 62 | user_def10 | datetime | Y |  |  |
| 63 | device | nvarchar(50) | N |  |  |
| 64 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 65 | create_by | nvarchar(25) | N |  |  |
| 66 | rowversion | timestamp | N |  |  |
| 67 | file_name_export | nvarchar(100) | Y |  |  |
| 68 | interface_plan_uom | nvarchar(40) | Y |  |  |
| 69 | interface_quantity | float | Y |  |  |
| 70 | posting_date | datetime | Y |  |  |
| 71 | reference_no | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_host_wms_trans_export | NONCLUSTERED | PK | record_id |  | 0/0/0/0 |

<a id="t_host_wms_trans_import"></a>
#### t_host_wms_trans_import

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:55:07 · Modified: 2024-10-29 11:27:47

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | record_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  |  |
| 3 | processing_code | nvarchar(40) | N |  | DEFAULT ('ADD') |
| 4 | processing_status | nvarchar(40) | N |  | DEFAULT ('PENDING') |
| 5 | app_id | varchar(40) | N |  |  |
| 6 | app_name | nvarchar(100) | N |  |  |
| 7 | tran_type | nvarchar(20) | N |  |  |
| 8 | sub_tran_type | nvarchar(20) | N |  |  |
| 9 | description | nvarchar(100) | Y |  |  |
| 10 | start_tran_datetime | datetime | N |  |  |
| 11 | end_tran_datetime | datetime | Y |  |  |
| 12 | warehouse | nvarchar(25) | N |  |  |
| 13 | to_warehouse | nvarchar(25) | Y |  |  |
| 14 | location | nvarchar(50) | Y |  |  |
| 15 | to_location | nvarchar(50) | Y |  |  |
| 16 | owner | nvarchar(50) | Y |  |  |
| 17 | to_owner | nvarchar(50) | Y |  |  |
| 18 | item_number | nvarchar(50) | Y |  |  |
| 19 | quantity | float | N |  |  |
| 20 | quantity_uom | nvarchar(10) | Y |  |  |
| 21 | after_quantity | float | Y |  |  |
| 22 | after_quantity_uom | nvarchar(10) | Y |  |  |
| 23 | lot_number | nvarchar(50) | Y |  |  |
| 24 | after_lot_number | nvarchar(50) | Y |  |  |
| 25 | expiry_date | datetime | Y |  |  |
| 26 | after_expiry_date | datetime | Y |  |  |
| 27 | serial_number | nvarchar(50) | Y |  |  |
| 28 | attribute1 | nvarchar(100) | Y |  |  |
| 29 | after_attribute1 | nvarchar(100) | Y |  |  |
| 30 | attribute2 | nvarchar(100) | Y |  |  |
| 31 | after_attribute2 | nvarchar(100) | Y |  |  |
| 32 | attribute3 | nvarchar(100) | Y |  |  |
| 33 | after_attribute3 | nvarchar(100) | Y |  |  |
| 34 | attribute4 | nvarchar(100) | Y |  |  |
| 35 | after_attribute4 | nvarchar(100) | Y |  |  |
| 36 | attribute5 | nvarchar(100) | Y |  |  |
| 37 | after_attribute5 | nvarchar(100) | Y |  |  |
| 38 | user_id | nvarchar(25) | Y |  |  |
| 39 | reference_number | nvarchar(50) | Y |  |  |
| 40 | control_number | nvarchar(50) | Y |  |  |
| 41 | lpn | nvarchar(25) | Y |  |  |
| 42 | after_lpn | nvarchar(25) | Y |  |  |
| 43 | status | nvarchar(10) | Y |  |  |
| 44 | after_status | nvarchar(10) | Y |  |  |
| 45 | zone | nvarchar(50) | Y |  |  |
| 46 | order_number | nvarchar(40) | Y |  |  |
| 47 | line_number | nvarchar(10) | Y |  |  |
| 48 | control_value_1 | nvarchar(100) | Y |  |  |
| 49 | control_value_2 | nvarchar(100) | Y |  |  |
| 50 | reason_code | nvarchar(20) | Y |  |  |
| 51 | user_def1 | nvarchar(100) | Y |  |  |
| 52 | user_def2 | nvarchar(2000) | Y |  |  |
| 53 | user_def3 | nvarchar(2000) | Y |  |  |
| 54 | user_def4 | nvarchar(100) | Y |  |  |
| 55 | user_def5 | nvarchar(100) | Y |  |  |
| 56 | user_def6 | nvarchar(100) | Y |  |  |
| 57 | user_def7 | float | Y |  |  |
| 58 | user_def8 | float | Y |  |  |
| 59 | user_def9 | datetime | Y |  |  |
| 60 | user_def10 | datetime | Y |  |  |
| 61 | device | nvarchar(50) | N |  |  |
| 62 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 63 | create_by | nvarchar(25) | N |  |  |
| 64 | rowversion | timestamp | N |  |  |
| 65 | file_name_export | nvarchar(100) | Y |  |  |
| 66 | interface_plan_uom | nvarchar(40) | Y |  |  |
| 67 | interface_quantity | float | Y |  |  |
| 68 | posting_date | datetime | Y |  |  |
| 69 | reference_no | nvarchar(50) | Y |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_wms_trans_import | CLUSTERED | PK | record_id |  | 0/0/0/0 |

<a id="t_host_wms_transfer_order"></a>
#### t_host_wms_transfer_order

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:55:04 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | transfer_order_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | record_type | nvarchar(10) | N |  | DEFAULT (N'MASTER') |
| 4 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 5 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 6 | plant | nvarchar(15) | Y |  |  |
| 7 | wh_id | nvarchar(25) | N |  |  |
| 8 | owner_id | nvarchar(40) | N |  |  |
| 9 | order_number | nvarchar(40) | N |  |  |
| 10 | type | nvarchar(30) | N |  |  |
| 11 | order_create_date | datetime | N |  | DEFAULT (getdate()) |
| 12 | order_status | nvarchar(10) | N |  | DEFAULT (N'OPEN') |
| 13 | expected_delivery_date | datetime | Y |  |  |
| 14 | user_def1 | nvarchar(50) | Y |  |  |
| 15 | user_def2 | nvarchar(50) | Y |  |  |
| 16 | user_def3 | nvarchar(50) | Y |  |  |
| 17 | user_def4 | nvarchar(50) | Y |  |  |
| 18 | user_def5 | float | Y |  |  |
| 19 | user_def6 | float | Y |  |  |
| 20 | user_def7 | datetime | Y |  |  |
| 21 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 22 | create_by | nvarchar(25) | N |  | DEFAULT (N'HostMgr') |
| 23 | host_source | nvarchar(100) | Y |  |  |
| 24 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_transfer_order | NONCLUSTERED | PK | transfer_order_id |  | 0/0/0/0 |

<a id="t_host_wms_transfer_order_detail"></a>
#### t_host_wms_transfer_order_detail

Rows: **0** · Size: 0 KB · Created: 2020-05-12 15:41:02 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | transfer_order_detail_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  |  |
| 3 | record_type | nvarchar(10) | N |  | DEFAULT (N'DETAIL') |
| 4 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 5 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 6 | plant | nvarchar(15) | Y |  |  |
| 7 | wh_id | nvarchar(25) | Y |  |  |
| 8 | order_number | nvarchar(40) | N |  |  |
| 9 | line_number | nvarchar(10) | N |  |  |
| 10 | item_number | nvarchar(25) | N |  |  |
| 11 | batch_number | nvarchar(25) | Y |  |  |
| 12 | order_quantity | float | N |  |  |
| 13 | move_plant | nvarchar(15) | Y |  |  |
| 14 | move_wh_id | nvarchar(4) | Y |  |  |
| 15 | move_item_number | nvarchar(25) | Y |  |  |
| 16 | move_batch_number | nvarchar(25) | Y |  |  |
| 17 | uom | nvarchar(20) | N |  |  |
| 18 | insert_date | datetime | Y |  | DEFAULT (getdate()) |
| 19 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 20 | create_by | nvarchar(25) | N |  | DEFAULT (N'HostMgr') |
| 21 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_host_wms_transfer_order_detail | NONCLUSTERED | PK | transfer_order_detail_id |  | 0/0/0/0 |

<a id="t_host_wms_update_expiration"></a>
#### t_host_wms_update_expiration

Rows: **0** · Size: 0 KB · Created: 2019-11-27 17:54:55 · Modified: 2024-10-29 11:27:46 · **HEAP**

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | item_master_id | varchar(40) | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  | DEFAULT (newid()) |
| 3 | record_type | nvarchar(10) | N |  | DEFAULT (N'MASTER') |
| 4 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 5 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 6 | wh_id | nvarchar(25) | Y |  |  |
| 7 | item_number | nvarchar(50) | N |  |  |
| 8 | batch_code | nvarchar(50) | N |  |  |
| 9 | expiry_date | datetime | N |  |  |
| 10 | user_def1 | nvarchar(50) | Y |  |  |
| 11 | user_def2 | nvarchar(50) | Y |  |  |
| 12 | user_def3 | nvarchar(50) | Y |  |  |
| 13 | user_def4 | nvarchar(50) | Y |  |  |
| 14 | user_def5 | float | Y |  |  |
| 15 | user_def6 | float | Y |  |  |
| 16 | user_def7 | datetime | Y |  |  |
| 17 | create_date | datetime | N |  |  |
| 18 | create_by | nvarchar(25) | N |  |  |
| 19 | host_source | nvarchar(100) | Y |  |  |
| 20 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| pk_t_host_wms_update_expiration | NONCLUSTERED | PK | item_master_id |  | 0/0/0/0 |

<a id="t_host_wms_update_invoice"></a>
#### t_host_wms_update_invoice

Rows: **0** · Size: 0 KB · Created: 2020-05-18 14:42:22 · Modified: 2024-10-29 11:27:48

| # | Column | Type | Null | Key | Default / Note |
|---:|---|---|:-:|---|---|
| 1 | invoice_id | uniqueidentifier | N | PK | DEFAULT (newid()) |
| 2 | host_record_id | varchar(40) | N |  |  |
| 3 | processing_code | nvarchar(40) | N |  | DEFAULT (N'ADD') |
| 4 | processing_status | nvarchar(40) | N |  | DEFAULT (N'PENDING') |
| 5 | wh_id | nvarchar(25) | N |  |  |
| 6 | invoice_no | nvarchar(50) | N |  |  |
| 7 | invoice_date | datetime | N |  |  |
| 8 | outbound_order_number | nvarchar(50) | N |  |  |
| 9 | tracking_number | nvarchar(50) | N |  |  |
| 10 | create_date | datetime | N |  | DEFAULT (getdate()) |
| 11 | create_by | nvarchar(25) | N |  | DEFAULT (N'HostMgr') |
| 12 | rowversion | timestamp | N |  |  |

Indexes:

| Index | Type | Unique | Keys | Included | Seeks / Scans / Lookups / Updates |
|---|---|:-:|---|---|---|
| PK_t_host_wms_update_invoice | CLUSTERED | PK | invoice_id |  | 0/0/0/0 |
