/**
 * view controller of EmployeeCheck view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.employeecheck.EmployeeCheckController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.inquiry-employeecheck-viewctrl',
	requires : ['CapsPay.view.common.eoremployeesearch.EorEmployeeSearch'],

	onCheckStubBtnClick : function(btn) {
		var me = this;
		var selectedCheck = me.lookupReference('employeeCheckGrid').getSelection()[0];
		if(selectedCheck != undefined) {
			var checkStubWin = Ext.create('Ext.window.Window', {
				width : 250,
				height : 120,
				closable : true,
				autoShow : true,
				layout : 'vbox',
				title : 'Check Stub',
				defaults : {
					labeWidth : 80
				},
				items : [{
					xtype : 'displayfield',
					itemId : 'checkNumberitemId',
					fieldLabel : 'Check #'
				},{
					xtype : 'displayfield',
					itemId : 'checkDateitemId',
					fieldLabel : 'Check Date'
				},{
					xtype : 'displayfield',
					itemId : 'payeeNameitemId',
					fieldLabel : 'Name'
				}]
			});
			
			checkStubWin.down('#checkNumberitemId').setValue(selectedCheck.get('checkNumber'));
			checkStubWin.down('#checkDateitemId').setValue(selectedCheck.get('checkDate'));
			checkStubWin.down('#payeeNameitemId').setValue(selectedCheck.get('payeeName'));
		} else {
			Helper.showMessage("No Selection","Please select a check in the list below",btn,Ext.MessageBox.INFO);
		}
		
    },
    
    // On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
		}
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
		this.lookupReference('empCheckForm').reset();
	},
	onSearchBtnClick : function(btn){
		var me = this;
		me.getEmployeeCheckList();
	},
	onCSVBtnClick : function(btn){
		
	},
	getEmployeeCheckList : function(){
		var me = this;
		var currentForm = me.lookupReference('empCheckForm').getValues();
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
/*		var clienHeaderId = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue();
		var projectHeaderId = Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue();*/
		var employeeCheckListStore = me.getStore('employeeCheckList');
		if (eorId > 0 ){
			var checkStatus = 0;
			var quarter = 0;
			if (currentForm.checks == 'allChecks') {
				checkStatus = null;
			} else if (currentForm.checks == 'activeChecks') {
				checkStatus = 'C';
			} else {
				checkStatus = 'V';
			} 
			if (currentForm.taxCalPeriod == 5) {
				quarter = 5;
			} else if (currentForm.taxCalPeriod == 1) {
				quarter = 1;
			} else if (currentForm.taxCalPeriod == 2) {
				quarter = 2;
			} else if (currentForm.taxCalPeriod == 3) { 
				quarter = 3;
			}
			else{
				quarter = 4;
			}
			employeeCheckListStore.getProxy().setExtraParams({
								'eorId' : eorId,
				                'eorEmployeeId' : currentForm.eorEmployeeId,
								'checkNumber' : currentForm.checkNumber,
								'searchState' : currentForm.state ? currentForm.state : null,
								'allCheckDates' : currentForm.isCheckDate ? 1 : 0,							
								'checkDateFrom' : currentForm.checkDateFrom ? currentForm.checkDateFrom : null,
								'checkDateTo' : currentForm.checkDateTo ? currentForm.checkDateTo : null,
								'taxYear' : currentForm.taxYear ? currentForm.taxYear : null,
								'checkStatus' : checkStatus == 0 ? null : checkStatus,
								'quarter' : quarter 
	
							});
			
			employeeCheckListStore.load(function(records, operation, success) {
				if(success) {
					var result = Ext.decode(operation._response.responseText);
					me.lookupReference('paidAmmount').setValue(result.totalsData.paid);

				}
			});
		} else {
			employeeCheckListStore.removeAll();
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
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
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
