/**
 * this is the State Minimum Call form of detail view
 * 
 * @author varun.malempati
 */

Ext.define('CapsPay.view.adminview.setup.statemincall.StateMinCallForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'setup-statemincallform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		labelSeparator : '',
		labelWidth : 100,
		anchor : '100%'
	},
	items : [
	/* hidden field value is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'State Min Call Id',
		name : 'stateMinCallId',
		hidden : true,
		width : '50%'
	}, {
		xtype : 'customtextfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */
	{
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			align : 'stretch',
			pack : 'start'
		},
		defaults : {
			maxWidth : 300,
			width : '50%'
		},
	items : [{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'State',
		bind : {
			store : '{stateList}'
		},
		valueField : 'state',
		displayField : 'state',
		queryMode : 'local',
		maxWidth : 210,
		allowBlank : false,
		name : 'stateCode'
	}, 
	{
			xtype : 'checkbox',
			fieldLabel : 'Active',
			inputValue : 1,
			uncheckedValue : 0,
			labelWidth : 50,
			margin : '0 0 0 10',
			checked : true,
			name : 'isActive'
		}]
		}, 
		{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Location',
		bind : {
			store : '{locationCodeList}'
		},
		valueField : 'locationId',
		displayField : 'locationCode',
		queryMode : 'local',
		maxWidth : 210,
		reference : 'locationCmb',
		name : 'locationId'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Min Call Hours',
		// hideTrigger : true,
		decimalPrecision : 2,
		allowBlank : false,
		maxLength : 5,
		minValue : 1,
		maxValue : 24,
		maxWidth : 210,
		name : 'minCall'
	}, {
		xtype : 'datefield',
		fieldLabel : 'Effective Date',
		allowBlank : false,
		format : Helper.getDefaultDateFormat(),
		maxWidth : 210,
		name : 'effectiveDate'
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