/**
 * Admin's setup - FUTA Credit Reduction form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.futacreditreduction.FutaCreditReductionForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'setup-futacreditreductionform',
	bodyPadding : '5 10 5 10',
	autoScroll : true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	defaults : {
		allowBlank : false,
	},
	fieldDefaults :{
		labelWidth : 100,
		labelSeparator : ''
	},
	items : [
	/* hidden field is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'Futa Credit Reduction Billing Id',
		hidden : true,
		allowBlank : true,
		name : 'futaCreditReductionBillingId',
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
		selectOnFocus : true,
		fieldLabel : 'State',
		forceSelection : true,
		anchor : '70%',
		maxWidth : 210,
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
		maxWidth : 210,
		name : 'year'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Rate',
		decimalPrecision : 4,
		anchor : '70%',
		maxWidth : 210,
		maxLength : 9,
		name : 'rate'
	}, {
		xtype : 'datefield',
		fieldLabel : 'Effective Date',
		anchor : '70%',
		maxWidth : 210,
		format : Helper.getDefaultDateFormat(),
		maxLength : 10,
		name : 'effectiveDate'
	}, {
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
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
	} ]
});