/**
 * Admin's rules - Fringe Type form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.fringetype.FringeTypeForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'rules-fringetypeform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 120
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Fringe Type Id',
		hidden : true,
		name : 'fringeTypeId',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Fringe Type',
		allowBlank : false,
		anchor : '70%',
		maxLength : 50,
		maxWidth : 300,
		name : 'fringeType'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Fringe Sub Type',
		allowBlank : false,
		anchor : '70%',
		maxLength : 50,
		maxWidth : 300,
		name : 'fringeSubType'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Description',
		anchor : '80%',
		maxWidth : 600,
		maxLength : 200,
		name : 'description'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Print Order',
		minValue : 0, // prevents negative numbers
		// Remove spinner buttons, and arrow key and mouse wheel listeners
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		anchor : '70%',
		maxLength : 4,
		maxWidth : 200,
		name : 'printOrder'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Calc Order',
		minValue : 0, // prevents negative numbers
		// Remove spinner buttons, and arrow key and mouse wheel listeners
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		anchor : '70%',
		maxLength : 4,
		maxWidth : 200,
		name : 'calcOrder'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Is Holiday',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isHoliday'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Is Vacation',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isVacation'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Is Pension',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isPension'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Is Welfare',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isWelfare'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Is Annuity',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isAnnuity'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Is 401k',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'is401k'
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Send to AP',
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isSendToAp'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'LiaGLAcct',
		anchor : '70%',
		maxLength : 30,
		maxWidth : 300,
		name : 'liableGLAccount'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
			labelWidth : 120,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'userId'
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
		}]
	}]
});