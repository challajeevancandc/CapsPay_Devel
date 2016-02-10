/**
 * Eor Employee Search view controller
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.common.eoremployeesearch.EorEmployeeSearchController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.eoremployeesearch-viewctrl',
	
	parentViewController : null,
	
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
		} else if (empSerch == 'employeeId'
				|| empSerch == 'Phone' || empSerch == 'Corp'
				|| empSerch == 'CorpFedId') {
			me.lookupReference('txtSSN').hide();
			me.lookupReference('txtEmployee').show();
			me.lookupReference('txtEmployee1').hide();
		}
	},
	
	onSubmitBtnClick : function() {
		var me = this;
		me.loadEorEmployeeList();
		/*var employeeSearchStore = me.getStore('eorEmpolyeeSearchList');
		employeeSearchStore.getProxy().setExtraParams({});
		employeeSearchStore.load();*/
	},
	
	onEnterKeyPressed : function(field, e) {
		var me = this;
		if (e.getKey() == e.ENTER) {
			me.loadEorEmployeeList();
		}
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.parentViewController.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
			me.parentViewController.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
			// close the window
			me.getView().destroy();
		}
	},
	
	loadEorEmployeeList : function() {
		var me = this;
		var eorId = Ext.ComponentQuery.query('#headerEorComboItemId')[0].getValue();
		var employeeSearchCombo = me.lookupReference('empSearchCombo');
		var searchType = employeeSearchCombo.getValue();
		var params = {'eorId' : eorId, 'searchType' : searchType, 'lastName' : '', 'employeeId' : '', 'phone' : '', 'corporation' : '', 'corporationFedId' : '','firstName' : ''};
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
		Helper.showProgressWin('Loading...','Please wait...');
		var employeeSearchStore = me.getStore('eorEmpolyeeSearchList');
		employeeSearchStore.getProxy().setExtraParams(params);
		employeeSearchStore.load(function(records, operation,success) {
			if(success) {
			}
			Ext.MessageBox.hide();
		});
	}
});