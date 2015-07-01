/**
 * Admin's setup - Deduction Limit form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.deductionlimits.DeductionLimitForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setupdeductionlimitform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 150
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'IdDeduction Limit',
		hidden : true,
		name : 'id',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'IsDeleted',
		hidden : true,
		name : 'deleted',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'combo',
		fieldLabel : 'Deduction Class',
		forceSelection : true,
		allowBlank : false,
		anchor : '70%',
		maxWidth : 400,
		valueField : 'id',
		displayField : 'value',
		queryMode : 'local',
		bind : {
			store : '{deductionClassList}'
		},
		name : 'deductionClass'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Year',
		allowDecimals : false,
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		anchor : '70%',
		maxLength : 4,
		maxWidth : 250,
		name : 'year'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Ytd Limit',
		decimalPrecision : 2,
		anchor : '70%',
		maxWidth : 250,
		maxLength : 16,
		name : 'ytdLimit'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Min Age For Catch Up',
		allowDecimals : false,
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		hideTriggers : true,
		anchor : '70%',
		maxWidth : 250,
		maxLength : 4,
		name : 'minAgeForCatchUp'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Catch Up Limit',
		decimalPrecision : 2,
		anchor : '70%',
		maxWidth : 250,
		maxLength : 16,
		name : 'catchUpLimit'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		// anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'tbspacer',
			width : 50
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : 5
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	} ]
});