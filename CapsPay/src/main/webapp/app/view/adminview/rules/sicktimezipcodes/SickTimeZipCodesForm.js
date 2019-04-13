/**
 * Admin's rules - Sick Time zip codes form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.sicktimezipcodes.SickTimeZipCodesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'rules-sicktimezipcodesform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor'
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'hiddenfield',
		fieldLabel : 'Sick Time Zip Code Id',
		name : 'sickTimeZipCodeId'
	}, {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		name : 'updateCount'
	},
	/* eof the hidden field */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Zip Code From',
		anchor : '25%',
		allowBlank : false,
		minWidth : 100,
		maxLength : 10,
		reference : 'txtZipCodeFrom',
		name : 'zipCodeFrom'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'Zip Code To',
		anchor : '25%',
		allowBlank : false,
		minWidth : 100,
		maxLength : 10,
		reference : 'txtZipCodeToCmb',
		name : 'zipCodeTo'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [{
			xtype : 'displayfield',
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