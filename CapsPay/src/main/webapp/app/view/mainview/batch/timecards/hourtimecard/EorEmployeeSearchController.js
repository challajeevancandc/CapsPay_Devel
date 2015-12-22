/**
 * Eor Employee Search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.EorEmployeeSearchController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-eoremployeesearch-viewctrl',
	hourcardController : null,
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
		var employeeSearchStore = me.getStore('eorEmpolyeeSearchList');
		employeeSearchStore.getProxy().setExtraParams({});
		employeeSearchStore.load();
	},
	onEmployeeSelect : function(view, record, item, index, e, eOpts ) {
		var me = this;
		if (selectedRecord != undefined) {
			me.hourcardController.lookupReference('ssnField').setValue(selectedRecord.get('ssn'));
			me.hourcardController.lookupReference('lastNameField').setValue(selectedRecord.get('lastName'));
			me.hourcardController.lookupReference('firstNameField').setValue(selectedRecord.get('firstName'));
			me.hourcardController.lookupReference('employeeTypeField').setValue(selectedRecord.get('employeeType'));
			me.hourcardController.lookupReference('addressField').setValue(selectedRecord.get('address'));
			me.hourcardController.lookupReference('corporationNameField').setValue(selectedRecord.get('corporation'));
			// close the window
			me.getView().destroy();
		}
	}
});