/**
 * view controller of Employee view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employee.EmployeeController',
				{
					extend : 'Ext.app.ViewController',
					mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
					alias : 'controller.inquiry-employee-viewctrl',
					
					onWorkStartDateChange : function(field, newVal, oldVal, eOpts) {
						var me = this;
						me.enableDateField(field, 'workStartDateFrom', 'workStartDateTo');
					},
					
					onCheckDateChange : function(field, newVal, oldVal, eOpts) {
						var me = this;
						me.enableDateField(field, 'checkDateFrom', 'checkDateTo');
					},
					
					enableDateField : function(field, fromRef, toRef) {
						var me = this;
						if (!field.getValue()) {
							me.lookupReference(fromRef).setValue(new Date());
							me.lookupReference(toRef).setValue(new Date());
						} else {
							me.lookupReference(fromRef).setValue('');
							me.lookupReference(toRef).setValue('');
						}
					},
					
					onClearBtnClick : function(btn) {
						var me = this;
						me.lookupReference('employeeSearchForm').reset();
					},
					
					//Drill down functionality
					onRowDoubleClick : function() {
						var me = this;
						var currentForm = me.lookupReference('employeeSearchForm').getValues();
						var selectedRecord  = me.lookupReference('employeeGrid').getSelectionModel().getSelection()[0].data;
						if (currentForm.drillId == 1) {
							Helper.showScreen("Timecards ","Timecards ", "timecards-icon",'batch-timecard', me, selectedRecord.batchId); 
						} 
						if (currentForm.drillId == 4) {
							Helper.showScreen("Employee Check ","Employee Check ", "table-icon",'inquiry-employeecheck', me, selectedRecord.eorEmployeeId); 
						}
						if (currentForm.drillId == 5) {
							Helper.showScreen("Payroll History ","Payroll History ", "table-icon",'inquiry-payrollhistory', me, selectedRecord.eorEmployeeId); 
						}
						if (currentForm.drillId == 6) {
							Helper.showScreen("EOR Employee ","EOR Employee ", "table-icon",'eor-eoremployee', me, selectedRecord.eorEmployeeId); 
						}
					},
					
					onSearchBtnClick : function(btn) {
						var me = this;
						var currentForm = me.lookupReference('employeeSearchForm').getValues();
						currentForm.ssn = '131641761';
						var eorEmployeeId = 1304564;
						if ((currentForm.ssn == null || currentForm.batchId == undefined) && (currentForm.batchId == null || currentForm.ssn == undefined) && (currentForm.checkNumber == null || currentForm.checkNumber == undefined)) {
							Helper.showMessage("Error", "You must enter either an SSN or a check number or a batch number.", Ext.MessageBox.ERROR);
						} else {
							me.getEmployeeDetails();
							if (currentForm.clientId == null || currentForm.clientId == '') {
								me.getClientList(eorEmployeeId);
							}
							me.getPayTypeComboList();
							me.getPerformanceTypeComboList();
							me.getUnionLocalComboList();
						}
					},
					
					onCSVBtnClick : function(btn) {

					},
					
					onSelectConsolidateBy : function(combo, record) {		
						var me = this;
						if (combo.getValue() == 'C') {
							me.lookupReference('paidPaymentRadioBtn').setValue(true);
						} else {
							me.lookupReference('bothPaymentRadioBtn').setValue(true);
						}
					},
				
					onEmpSearchComboSelect : function(cmb, record, eOpts) {
						var me = this;
						var empSerch = cmb.getValue();
						if (empSerch == 'SSN') {
							me.lookupReference('txtSSN').show();
							me.lookupReference('txtEmployee').hide();
							me.lookupReference('txtEmployee1').hide();
						} else if (empSerch == 'SSN4LastName') {
							me.lookupReference('txtSSN').show();
							me.lookupReference('txtEmployee').show();
							me.lookupReference('txtEmployee1').hide();
						} else if (empSerch == 'Names') {
							me.lookupReference('txtSSN').hide();
							me.lookupReference('txtEmployee').show();
							me.lookupReference('txtEmployee1').show();
						} else if (empSerch == 'idEmployee'
								|| empSerch == 'Phone' || empSerch == 'Corp'
								|| empSerch == 'CorpFedId') {
							me.lookupReference('txtSSN').hide();
							me.lookupReference('txtEmployee').show();
							me.lookupReference('txtEmployee1').hide();
						}

					},
					
					getEmployeeDetails : function() {
						var me = this;
						var employeeInquiryListStore = me.getStore('employeeList');
						var currentForm = me.lookupReference('employeeSearchForm').getValues();
						var paymentStatus = 1;
						var consolidatedBy = 0;
						
						if (currentForm.paymentStatus == 'Both') {
							paymentStatus = 1;
						} else if (currentForm.paymentStatus == 'Paid') {
							paymentStatus = 2;
						} else {
							paymentStatus = 3;
						}
						
						if (currentForm.consolidateBy == 'N') {
							consolidatedBy = 0;
						} else if (currentForm.consolidateBy == 'B') {
							consolidatedBy = 1;
						} else {
							consolidatedBy = 2;
						}
						employeeInquiryListStore.getProxy().setExtraParams({
							'ssn' : '131641761', // currentForm.ssn,
							'clientId' : currentForm.clientId,
							'projectId' : currentForm.projectId,
							'unionId' : currentForm.unionId,
							'occupationId' : currentForm.scheduleOccupationId,
							'payType' : currentForm.payTypeId,
							'batchId' : currentForm.batchId,
							'voucherNumber' : currentForm.voucherNumber,
							'checkNumber' : currentForm.checkNumber,
							'isAllWorkDates' : currentForm.isAllWorkDates,
							'workStartDateFrom' : currentForm.workStartDateFrom,
							'workStartDateTo' : currentForm.workStartDateTo,
							'isAllCheckDates' : currentForm.isAllCheckDates,
							'checkDateFrom' : currentForm.checkDateFrom,
							'checkDateTo' : currentForm.checkDateTo,
							'consolidatedBy' : consolidatedBy,
							'paymentStatus' : paymentStatus
						});
						employeeInquiryListStore.load(function(records, operation, success) {
							if(success) {
								var result = Ext.decode(operation._response.responseText);
								me.lookupReference('totalUnits').setValue(result.totalsData.payUnits);
								me.lookupReference('totalPensionUnits').setValue(result.totalsData.pensionHours);
								me.lookupReference('totalAmount').setValue(result.totalsData.payAmount);
								me.lookupReference('totalPaid').setValue(result.totalsData.payAmount);
								me.lookupReference('employeeNameTxt').setValue(result.employeeName);
								me.lookupReference('employeeCorporationTxt').setValue('');
							}
						});
					},
					
					getClientList : function (eorEmployeeId) {
						var me = this;
						var employeeClientListStore = me.getStore('clientComboList');
						employeeClientListStore.getProxy().setExtraParams({
							'eorEmployeeId' :  1304564
						});
						employeeClientListStore.load();
					},
					
					onClientSelect : function () {
						var me = this;
						var employeeProjectListStore = me.getStore('projectComboList');
						var currentForm = me.lookupReference('employeeSearchForm').getValues();
						if (currentForm.clientId != null && currentForm.clientId != "") {
							employeeProjectListStore.getProxy().setExtraParams({
								'eorEmployeeId' :  1304564,
								'clientId' : currentForm.clientId
							});
							employeeProjectListStore.load();
						}
					},
					
					onProjectSelect : function() {
						var me = this;
						var employeeBatchListStore = me.getStore('batchComboList');
						var currentForm = me.lookupReference('employeeSearchForm').getValues();
						if (currentForm.projectId != null && currentForm.projectId != "") {
							employeeBatchListStore.getProxy().setExtraParams({
								'eorEmployeeId' :  1304564,
								'clientId' : currentForm.clientId,
								'projectId' : currentForm.projectId
							});
							employeeBatchListStore.load();
						}
					},
					
					getUnionLocalComboList : function() {
						var me = this;
						var unionLocalComboStore = me.getStore('unionComboList');
						var contarctType = '';
						if (me.lookupReference('projectCmb').getSelectedRecord() != undefined) {
							contarctType = me.lookupReference('projectCmb').getSelectedRecord().get('contractType');
						}
						unionLocalComboStore.getProxy().setExtraParams({
							'eorEmployeeId' :  1304564,
							'contractType' : contarctType
						});
						unionLocalComboStore.load();
					},
					
					getPerformanceTypeComboList : function() {
						var me = this;
						var performanceTypeComboStore = me.getStore('performanceTypeCmb');
						performanceTypeComboStore.getProxy().setExtraParams({
							'projectEmployeeId' :  1304564,
							'scheduleOccupationId' : 0
						});
						performanceTypeComboStore.load();
					},
					
					getPayTypeComboList : function() {
						var me = this;
						var payTypeComboStore = me.getStore('payTypeCmb');
						payTypeComboStore.getProxy().setExtraParams({
							'eorEmployeeId' :  1304564,
							'description' :  ''
						});
						payTypeComboStore.load();
					}
					
				});
