/**
 * Admin's rules - Sick Time Accrual Rules form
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
		hidden : true,
		name : 'sickTimeZipCodeId',
		anchor : '70%'
	}, {
		xtype : 'hiddenfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'container',
		layout : 'column',
		items : [{
			columnWidth : 0.50,
			xtype : 'container',
			maxWidth : 510,
			layout : {
				type : 'vbox',
				align : 'stretch'
			},
			items : [{
				xtype : 'customtextfield',
				fieldLabel : 'Zip Code From',
				labelWidth : 130,
				allowBlank : false,
				maxLength : 45,
				reference : 'zipCodeFromCmb',
				name : 'zipCodeFrom'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Zip Code To',
				labelWidth : 130,
				allowBlank : false,
				maxLength : 45,
				reference : 'zipCodeToCmb',
				name : 'zipCodeTo'
			}]
		}]
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '0 5 0 0',
		items : [{
			xtype : 'displayfield',
			labelWidth : 130,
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
		}]
	}]
});