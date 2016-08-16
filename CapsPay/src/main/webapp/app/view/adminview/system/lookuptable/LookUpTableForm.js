/**
 * this is the lookup table form of detail view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.lookuptable.LookUpTableForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : ['CapsPay.view.common.CustomForm'],
	xtype : 'system-lookuptableform',
	isDuplicateBtn : true,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		labelSeparator : '',
		anchor : '100%',
		labelWidth : 100

	},
	items : [
	/* hidden field value is used to save the form */
	{
		xtype : 'numberfield',
		fieldLabel : 'LookUp Id',
		maxLength : 45,
		hidden : true,
		name : 'lookupId'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'UpdateCount',
		hidden : true,
		name : 'updateCount'
	},
	/* end */
	{
		fieldLabel : 'Lookup Name',
		maxLength : 45,
		maxWidth : 400,
		allowBlank : false,
		reference : 'txtLookupName',
		name : 'lookupName'
	}, {
		fieldLabel : 'Value',
		maxLength : 255,
		maxWidth : 400,
		allowBlank : false,
		reference : 'txtValue',
		name : 'value'
	}, {
		xtype : 'customnumberfield',
		fieldLabel : 'Value Number',
		hideTrigger : true,
		decimalPrecision : 2,
		maxLength : 9,
		maxWidth : 180,
		allowBlank : false,
		name : 'valueNumber',
		renderer : Ext.util.Format.numberRenderer('0.00')
	}, {
		fieldLabel : 'Description',
		maxLength : 255,
		maxWidth : 400,
		allowBlank : false,
		name : 'description'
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
	}

	]

});