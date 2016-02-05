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
						me.lookupReference('employeeForm').reset();
					},
					onSearchBtnClick : function(btn) {
						var me = this;
						me.getEmployeeDetails();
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
						
//						Helper.showMessage("Error", "You must enter either SSN or a check number or a batch number.", Ext.MessageBox.INFO);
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
							'ssn' : '542393982', // currentForm.ssn,
							'clientId' : currentForm.clientId,
							'projectId' : currentForm.projectId,
							'unionId' : currentForm.unionId,
							'occupationId' : currentForm.occupationId,
							'payType' : currentForm.payType,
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
							}
						});
					}
				});
