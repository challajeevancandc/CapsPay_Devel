/**
 * Admin's setup - FUTA Credit Reduction form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-futacreditreductionform',
	bodyPadding : '20 10 20 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		labelWidth : 100,
		allowBlank : false,
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Idfuta Credit Reduction Billing',
		hidden : true,
		allowBlank : true,
		name : 'id',
		anchor : '70%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		allowBlank : true,
		name : 'updateCount',
		anchor : '70%'
	},
	/* eof the hidden field */
	{
		xtype : 'combo',
		fieldLabel : 'State',
		forceSelection : true,
		anchor : '70%',
		maxWidth : 400,
		valueField : 'state',
		displayField : 'state',
		queryMode : 'local',
		bind : {
			store : '{stateList}'
		},
		name : 'state'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Year',
		allowDecimals : false,
		hideTrigger : true,
		keyNavEnabled : false,
		mouseWheelEnabled : false,
		minValue : 2010,
		anchor : '70%',
		maxLength : 4,
		maxWidth : 250,
		name : 'year'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Rate',
		decimalPrecision : 4,
		anchor : '70%',
		maxWidth : 250,
		maxLength : 9,
		name : 'rate'
	}, {
		xtype : 'datefield',
		fieldLabel : 'Effective Date',
		anchor : '70%',
		maxWidth : 250,
		format : Helper.getDefaultDateFormat(),
		value : new Date(),
		maxLength : 10,
		name : 'effectiveDate'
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