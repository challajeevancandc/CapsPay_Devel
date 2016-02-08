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
				                'eorEmployeeId' : 1511456,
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
		else if (empSerch == 'employeeId' || empSerch == 'Phone' || empSerch == 'Corp' || empSerch == 'CorpFedId') {
			this.lookupReference('txtSSN').hide();
			this.lookupReference('txtEmployee').show();
			this.lookupReference('txtEmployee1').hide();
		}
		
	}
});
