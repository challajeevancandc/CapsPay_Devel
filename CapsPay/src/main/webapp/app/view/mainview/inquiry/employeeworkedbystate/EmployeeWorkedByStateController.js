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
		this.lookupReference('empWorkedByStateForm').reset();
	},
	onSearchBtnClick : function(btn){
     var me = this;
     me.getEmployeeWorkedByStateList();
	},
	onCSVBtnClick : function(btn){
		
	},
	getEmployeeWorkedByStateList : function(){

		var me = this;
		var currentForm = me.lookupReference('empWorkedByStateForm').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
/*		var clienHeaderId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		var projectHeaderId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();*/
		var employeeWorkedByStateListStore = me.getStore('employeeWorkedByStateList');
		if (eorId > 0 ){
			employeeWorkedByStateListStore.getProxy().setExtraParams({
				               
				                'eorEmployeeId' : currentForm.eorEmployeeId,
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
		} else if (empSerch == 'employeeId' || empSerch == 'Phone' || empSerch == 'Corp' || empSerch == 'CorpFedId') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').hide();
		}
	},
	
	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.loadEorEmployeeList();
		}
	},
	
	loadEorEmployeeList : function() {
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var employeeSearchCombo = me.lookupReference('empSearchCmb');
		var searchType = employeeSearchCombo.getValue();
		var params = {'eorId' : eorId, 'searchType' : searchType, 'ssn' : '', 'lastName' : '', 'employeeId' : '', 'phone' : '', 'corporation' : '', 'corporationFedId' : '','firstName' : ''};
		if(employeeSearchCombo.getRawValue().trim().length < 0) {
			Helper.showMessage('Info', "At least one parameter must be selected.", null, Ext.MessageBox.INFO);
			return false;
		}
		if(searchType == "SSN") {
			var ssn = me.lookupReference('txtSSN').getValue();
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{9}$/;
			if(!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be a valid SSN with 9 digits.", null, Ext.MessageBox.INFO);
				return ;
			}
			params.ssn = ssn;
			me.getEorEmployeeList(params);
			
		} else if(searchType == "SSN4LastName") {
			var ssn = me.lookupReference('txtSSN').getValue();
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{4}$/;
			if(!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
				return ;
			}
			params.ssn = ssn;
			params.lastName = me.lookupReference('txtEmployee').getValue();
			me.getEorEmployeeList(params);
		} else if(searchType == "EmployeeId") {
			params.employeeId = me.lookupReference('txtEmployee').getValue();
			me.getEorEmployeeList(params);
		} else if(searchType == "Phone") {
			params.phone = phone;
			me.getEorEmployeeList(params);
		} else if(searchType == "Corp") {
			params.corporation = corporation;
			me.getEorEmployeeList(params);
		} else if(searchType == "CorpFedId") {
			params.corporationFedId = corporationFedId;
			me.getEorEmployeeList(params);
		} else {
			params.lastName = me.lookupReference('txtEmployee').getValue();
			params.firstName = me.lookupReference('txtEmployee1').getValue();
			me.getEorEmployeeList(params);
		}
	},
	
	getEorEmployeeList : function(params) {
		var me = this;
		var eorEmployeeSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
		var eorEmployeeSearchViewController = eorEmployeeSearchWindow.getController();
		
		eorEmployeeSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
		if (params.searchType == "SSN") {
			eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(params.ssn);
		} else if(params.searchType == "SSN4LastName") {
			eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.ssn);
		} else if(searchType == "EmployeeId") {
			eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.employeeId);
		} else if(params.searchType == "Phone") {
			eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.phone);
		} else if(params.searchType == "Corp") {
			eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.corporation);
		} else if(params.searchType == "CorpFedId") {
			eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.corporationFedId);
		} else {
			eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.lastName);
			eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.firstName);
		}
		
		var eorEmployeeSearchStore = eorEmployeeSearchViewController.getStore('eorEmpolyeeSearchList');
		eorEmployeeSearchStore.getProxy().setExtraParams(params);
		eorEmployeeSearchStore.load(function(records,operation,success) {
			if (success) {
				/*if (eorEmployeeSearchStore.getCount() == 0) {
					Helper.showMessage('Error','No Employee found for me criteria.',null,Ext.MessageBox.ERROR);
				} else if(eorEmployeeSearchStore.getCount() == 1) {
					var selectedRecord = eorEmployeeSearchStore.getAt(0);
					me.lookupReference('empSearchCombo').setValue(params.searchType);
					me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
					// close the window
					eorEmployeeSearchWindow.destroy();
				}*/
			}
		});
    	// pass parent controller to pop up window
		eorEmployeeSearchViewController.parentViewController = me;
	}
});
