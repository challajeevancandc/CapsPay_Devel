/**
 * view controller of Employee view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.inquiry.employee.EmployeeController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on
	 * respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.inquiry-employee-viewctrl',

	onEmpSearchComboSelect : function(cmb, record, eOpts) {

		var empSerch = cmb.getValue();
		
		if (empSerch == 'idEmployee') {
			this.lookupReference('employeeNumTxt').show();	//
			this.lookupReference('ssnTxt').hide();
			this.lookupReference('ssn4last_name').hide();
			this.lookupReference('last_first_name').hide();
			this.lookupReference('phoneTxt').hide();
			this.lookupReference('corpnameTxt').hide();
			this.lookupReference('corpfedidTxt').hide();
		} 
		else if (empSerch == 'SSN') {
			this.lookupReference('employeeNumTxt').hide();	//
			this.lookupReference('ssnTxt').show();
			this.lookupReference('ssn4last_name').hide();
			this.lookupReference('last_first_name').hide();
			this.lookupReference('phoneTxt').hide();
			this.lookupReference('corpnameTxt').hide();
			this.lookupReference('corpfedidTxt').hide();
		}
		else if (empSerch == 'SSN4LastName') {
			this.lookupReference('employeeNumTxt').hide();
			this.lookupReference('ssnTxt').hide();
			this.lookupReference('ssn4last_name').show();	//
			this.lookupReference('last_first_name').hide();
			this.lookupReference('phoneTxt').hide();
			this.lookupReference('corpnameTxt').hide();
			this.lookupReference('corpfedidTxt').hide();
		}
		else if (empSerch == 'Name') {
			this.lookupReference('employeeNumTxt').hide();
			this.lookupReference('ssnTxt').hide();
			this.lookupReference('ssn4last_name').hide();
			this.lookupReference('last_first_name').show();		//
			this.lookupReference('phoneTxt').hide();
			this.lookupReference('corpnameTxt').hide();
			this.lookupReference('corpfedidTxt').hide();
		}
		else if (empSerch == 'Phone') {
			this.lookupReference('employeeNumTxt').hide();
			this.lookupReference('ssnTxt').hide();
			this.lookupReference('ssn4last_name').hide();
			this.lookupReference('last_first_name').hide();
			this.lookupReference('phoneTxt').show();	//
			this.lookupReference('corpnameTxt').hide();
			this.lookupReference('corpfedidTxt').hide();
		}
		else if (empSerch == 'Corp') {
			this.lookupReference('employeeNumTxt').hide();
			this.lookupReference('ssnTxt').hide();
			this.lookupReference('ssn4last_name').hide();
			this.lookupReference('last_first_name').hide();
			this.lookupReference('phoneTxt').hide();
			this.lookupReference('corpnameTxt').show();		//
			this.lookupReference('corpfedidTxt').hide();
		}
		else if (empSerch == 'CorpFedId') {
			this.lookupReference('employeeNumTxt').hide();
			this.lookupReference('ssnTxt').hide();
			this.lookupReference('ssn4last_name').hide();
			this.lookupReference('last_first_name').hide();
			this.lookupReference('phoneTxt').hide();
			this.lookupReference('corpnameTxt').hide();
			this.lookupReference('corpfedidTxt').show();	//
		}
	}
});
