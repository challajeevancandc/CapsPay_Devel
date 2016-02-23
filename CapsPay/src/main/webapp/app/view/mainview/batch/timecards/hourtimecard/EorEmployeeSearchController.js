/**
 * Eor Employee Search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.EorEmployeeSearchController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-eoremployeesearch-viewctrl',
	//hourcardController : null,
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
	/*onEmployeeSelect : function(view, record, item, index, e, eOpts ) {
		var me = this;
		if (record != undefined) {
			me.hourcardController.lookupReference('ssnField').setValue(selectedRecord.get('ssn'));
			me.hourcardController.lookupReference('lastNameField').setValue(selectedRecord.get('lastName'));
			me.hourcardController.lookupReference('firstNameField').setValue(selectedRecord.get('firstName'));
			me.hourcardController.lookupReference('employeeTypeField').setValue(selectedRecord.get('employeeType'));
			me.hourcardController.lookupReference('addressField').setValue(selectedRecord.get('address'));
			me.hourcardController.lookupReference('corporationNameField').setValue(selectedRecord.get('corporation'));
			me.hourcardController.lookupReference('employeePanel').loadRecord(record);
			// close the window
			me.getView().destroy();
		}
	},*/
	loadEorEmployeeList : function() {
		var me = this;
		var eorId = sessionStorage.getItem("tc_eorId");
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