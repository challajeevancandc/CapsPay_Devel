/**
 * view controller of EmployeeWorkedByState view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employeeworkedbystate.EmployeeWorkedByStateController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.inquiry-employeeworkedbystate-viewctrl',
	
	onEmployeeWorkedByStateViewRender : function() {
		// Write code here to populate default values in view
		// after view render
		var me = this;		
		var employeeWorkedByStateOfficeStore = me.getStore('OfficeComboList');
		employeeWorkedByStateOfficeStore.load(function(records, operation, success) {
					if (success && records.length > 0) {
						me.getStore('OfficeComboList').insert(0, { 'officeId' : 0, 'processCenterName' : '* - ALL OFFICES' });
						// set Default value for office combo
						//me.lookupReference('batchInquiryOfficeCombo').setValue(0);
					}
				});
	},
	onWorkStartDateChange : function(field,newVal,oldVal,eOpts){
		this.enableDateField(field,'fromWorkStartDate','toWorkStartDate');
	},
	onCheckDateChange : function(field,newVal,oldVal,eOpts){
		this.enableDateField(field,'fromCheckDate','toCheckDate');
	},
	enableDateField : function(field,fromRef,toRef){
		if(!field.getValue()){
			this.lookupReference(fromRef).setValue(new Date());
    		this.lookupReference(toRef).setValue(new Date());
		}else{
			this.lookupReference(fromRef).setValue('');
    		this.lookupReference(toRef).setValue('');
		}
	},
	onClearBtnClick : function(btn){
		this.lookupReference('employeeWorkedByStateForm').reset();
	},
	onSearchBtnClick : function(btn){
     var me = this;
     me.getEmployeeWorkedByStateList();
	},
	onCSVBtnClick : function(btn){
		
	},
	getEmployeeWorkedByStateList : function(){

		var me = this;
		var currentForm = me.lookupReference('employeeWorkedByStateForm').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
/*		var clienHeaderId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		var projectHeaderId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();*/
		var employeeWorkedByStateListStore = me.getStore('employeeWorkedByStateList');
		if (eorId > 0 ){
			employeeWorkedByStateListStore.getProxy().setExtraParams({
				               
				                'eorEmployeeId' : 1511456,
								'officeId' : currentForm.officeId,
								'searchState' : currentForm.state ? currentForm.state : null,
								'allCheckDates' : currentForm.isCheckDate ? 1 : 0,
								'allWorkDates' : currentForm.isWorkStartDate ? 1 : 0,
								'workStartDateFrom' : currentForm.workStartDateFrom ? currentForm.workStartDateFrom : null,
								'workEndDateTo' : currentForm.workEndDateTo ? currentForm.workEndDateTo : null,								
								'checkDateFrom' : currentForm.checkDateFrom ? currentForm.checkDateFrom : null,
								'checkDateTo' : currentForm.checkDateTo ? currentForm.checkDateTo : null,
								'consolidateBy' : currentForm.showTotals == 'showDailyTotal' ? 1 : 2,
								'workStartDate' : currentForm.endOfWeek == 'sunday' ? 2 : 1
	
							});
			employeeWorkedByStateListStore.load(function(records, operation, success) {
				if(success) {
					var result = Ext.decode(operation._response.responseText);
					me.lookupReference('dspTotalUnits').setValue(result.totalsData.payUnits);
					me.lookupReference('dspGross').setValue(result.totalsData.grossAmount);
					me.lookupReference('dspTotalDays').setValue(result.totalsData.workDays);
					me.lookupReference('dspTaxable').setValue(result.totalsData.taxableGross);
					me.lookupReference('dspNonTaxable').setValue(result.totalsData.nonTaxableGross);

				}
			});
		} else {
			employeeWorkedByStateListStore.removeAll();
		}
	},
	onEmpSearchComboSelect : function(cmb, record, eOpts) {

		var empSerch = cmb.getValue();
		
		if (empSerch == 'SSN') {
			this.lookupReference('txtSSN').show();
			this.lookupReference('txtEmployee').hide();
			this.lookupReference('txtEmployee1').hide();
		}
		else if (empSerch == 'SSN4LastName') {
			this.lookupReference('txtSSN').show();
			this.lookupReference('txtEmployee').show();
			this.lookupReference('txtEmployee1').hide();
		}
		else if (empSerch == 'Names') {
			this.lookupReference('txtSSN').hide();
			this.lookupReference('txtEmployee').show();
			this.lookupReference('txtEmployee1').show();
		}
		else if (empSerch == 'idEmployee' || empSerch == 'Phone' || empSerch == 'Corp' || empSerch == 'CorpFedId') {
			this.lookupReference('txtSSN').hide();
			this.lookupReference('txtEmployee').show();
			this.lookupReference('txtEmployee1').hide();
		}
		
	}
});
