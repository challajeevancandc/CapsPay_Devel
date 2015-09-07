/**
 * This is ClientEmployees
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientemployees.ClientEmployeesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm',
			'CapsPay.view.common.CustomCombo' ],
	xtype : 'client-clientemployeesform',
	autoScroll : true,
	bodyPadding : '5 10 5 10',
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 125
	},
	items : [
	/* hidden field value is used to save the form */
	{
		fieldLabel : 'Idproject Location',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Last Name',
		maxWidth : 500,
		width:'100%',
		allowBlank:false,
		name : 'lastName',
		maxLength : 30
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'First Name',
		maxWidth : 500,
		width:'100%',
		allowBlank:false,
		name : 'firstName',
		maxLength : 30
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [ {
			xtype : 'customtextfield',
			fieldLabel : 'SSN',
			maxWidth : 250,
			width : '35%',
			labelWidth : 125,
			allowBlank : false,
			name : 'ssn'
		}, {
			xtype : 'textfield',
			fieldLabel : 'Email',
			margin : '0 0 0 20',
			maxWidth : 300,
			labelWidth : 40,
			name : 'email',
			vtype:'email',
			allowBlank:false,
			width : '50%',
		} ]
	},
	{
		xtype : 'checkbox',
		fieldLabel : 'Corporation',
		name : '',
	},
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'SUTA State',
//		bind : {
//			store : '{countryList}'
//		},
//		listConfig : {
//			minWidth : 300
//		},
		maxWidth : 250,
		width : '100%',
		valueField : 'iso',
		displayField : 'name',
		queryMode : 'local',
		name : ''
	},{
		xtype : 'customtextfield',
		fieldLabel : 'A/M Emp Num (SSN)',
		maxWidth : 250,
		width:'100%',
		name : 'phone1',
		maxLength : 20
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			labelWidth : 125,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 15,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		} ]
	}
 ]
});