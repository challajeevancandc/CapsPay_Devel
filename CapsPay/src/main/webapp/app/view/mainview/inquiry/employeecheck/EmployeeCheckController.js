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
			me.lookupReference('txtSSN').reset();
		} else if (empSerch == 'SSN4LastName') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSerch == 'Names') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').show();
			me.lookupReference('txtEmployee').reset();
			me.lookupReference('txtEmployee1').reset();
		} else if (empSerch == 'EmployeeId' || empSerch == 'Phone' || empSerch == 'Corp' || empSerch == 'CorpFedId') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').hide();
			me.lookupReference('txtEmployee').reset();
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
		var params = {'eorId' : eorId, 'searchType' : searchType, 'searchBy' : ''};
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
			params.searchBy = ssn;
			me.getEorEmployeeList(params);
			
		} else if(searchType == "SSN4LastName") {
			var ssn = me.lookupReference('txtEmployee').getValue();
			var lastName = me.lookupReference('txtEmployee1').getValue();
			ssn = ssn.replace(/-/g, "");
			var regExp = /^\d{4}$/;
			if(!regExp.test(ssn)) {
				Helper.showMessage('Invalid Search', "Search must be the last 4 digits of the SSN with or without a partial or whole Last name.", null, Ext.MessageBox.INFO);
				return ;
			}
			params.searchBy = ssn +''+ lastName;
			me.getEorEmployeeList(params);//ssn n lastname
		} else if(searchType == "EmployeeId") {
			var employeeId = me.lookupReference('txtEmployee').getValue();
			params.searchBy = employeeId;
			me.getEorEmployeeList(params);//emp id
		} else if(searchType == "Phone") {
			var phone = me.lookupReference('txtEmployee').getValue();
			params.searchBy = phone;
			me.getEorEmployeeList(params);
		} else if(searchType == "Corp") {
			var corporation = me.lookupReference('txtEmployee').getValue();
			params.searchBy = corporation;
			me.getEorEmployeeList(params);
		} else if(searchType == "CorpFedId") {
			var corporationFedId = me.lookupReference('txtEmployee').getValue();
			params.searchBy = corporationFedId;
			me.getEorEmployeeList(params);
		} else {
			var lastName = me.lookupReference('txtEmployee').getValue();
			var firstName = me.lookupReference('txtEmployee1').getValue();
			params.searchBy = lastName + '#' + firstName;
			me.getEorEmployeeList(params);
		}
	},
	
	getEorEmployeeList : function(params) {
		var me = this;
		var eorEmployeeSearchWindow = Ext.create('CapsPay.view.common.eoremployeesearch.EorEmployeeSearch');
		var eorEmployeeSearchViewController = eorEmployeeSearchWindow.getController();
		Helper.showProgressWin('Loading...','Please wait...');
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		eorEmployeeSearchViewController.lookupReference('empSearchCombo').setValue(params.searchType);
		if (params.searchType == "SSN") {
			eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(params.searchBy);
		} /*else if(params.searchType == "SSN4LastName") {
			eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
			eorEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
		} else if(params.searchType == "EmployeeId" || params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId") {
			eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
		} else {
			eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
			eorEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
		}*/
		var eorEmployeeSearchStore = eorEmployeeSearchViewController.getStore('eorEmpolyeeSearchList');
		eorEmployeeSearchStore.getProxy().setExtraParams(params);
		eorEmployeeSearchStore.load(function(records,operation,success) {
			if (success) {
				Ext.MessageBox.hide();
				if (eorEmployeeSearchStore.getCount() == 0) {
					eorEmployeeSearchWindow.destroy();
//					Helper.showMessage('Error','No Employee found for me criteria.',null,Ext.MessageBox.ERROR);
					if (searchType == "EmployeeId") {
						Helper.showMessage('No Employee','No Employee with EmployeeId like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
					} else if (searchType == "SSN4LastName") {
						Helper.showMessage('No Employee','No Employee with this SSN ' + me.lookupReference('txtEmployee').getValue() + ' and Last Name with ' + me.lookupReference('txtEmployee1').getValue() + '.',null,Ext.MessageBox.ERROR);
					} else if (searchType == "Names") {
						Helper.showMessage('No Employee','No Employee with this Last Name ' + me.lookupReference('txtEmployee').getValue() + ', First Name with ' + me.lookupReference('txtEmployee1').getValue() + '.',null,Ext.MessageBox.ERROR);
					} else if (searchType == "Phone") {
						Helper.showMessage('No Employee','No Employee with phone1 like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
					} else if (searchType == "Corp") {
						Helper.showMessage('No Employee','No Employee with Corp Name like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
					} else if (searchType == "CorpFedId") {
						Helper.showMessage('No Employee','No Employee with Fed Id like ' + me.lookupReference('txtEmployee').getValue() + '.',null,Ext.MessageBox.ERROR);
					}
				} else if(eorEmployeeSearchStore.getCount() == 1) {
					var selectedRecord = eorEmployeeSearchStore.getAt(0);
					var ssn = me.lookupReference('txtSSN').getValue();
					ssn = ssn.replace(/-/g, "");
					if (searchType == 'SSN') {
						if (selectedRecord.get('ssn') != ssn) {
							eorEmployeeSearchViewController.lookupReference('eorEmployeeSearchGrid').setTitle('No exact match on the SSN. The results below match on 7 or 8 digits');
							eorEmployeeSearchViewController.lookupReference('txtSSN').setValue(ssn);
						}
					} else {
						var currentEmployee = selectedRecord.get('lastName') +', ' +selectedRecord.get('firstName');
						me.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
						me.lookupReference('dspCurrentEmployee').setValue(currentEmployee);
						me.lookupReference('dspCurrentCorporation').setValue(selectedRecord.get('corporationName'));
						// close the window
						eorEmployeeSearchWindow.destroy();
					}
				} else {
					if(params.searchType == "SSN4LastName") {
						eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
						eorEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
					} else if(params.searchType == "EmployeeId" || params.searchType == "Phone" || params.searchType == "Corp" || params.searchType == "CorpFedId") {
						eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(params.searchBy);
					} else {
						eorEmployeeSearchViewController.lookupReference('txtEmployee').setValue(me.lookupReference('txtEmployee').getValue());
						eorEmployeeSearchViewController.lookupReference('txtEmployee1').setValue(me.lookupReference('txtEmployee1').getValue());
					}
				}
			}
			
		});
		me.lookupReference('empSearchCombo').setValue('SSN');
    	// pass parent controller to pop up window
		eorEmployeeSearchViewController.parentViewController = me;
	}
});
