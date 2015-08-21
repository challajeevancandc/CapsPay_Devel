''/**
 * this is the lookup table form of detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.lookuptbl.LookUpTblForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'system-lookuptblform',
	isDuplicateBtn : true,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		allowBlank : false
	},
	fieldDefaults : {
		labelSeparator : '',
		anchor : '100%',
		labelWidth : 100

	},
	items : [
	/*hidden field value is used to save the form*/
	{
		fieldLabel : 'IdLookUp',
		maxLength : 45,
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		value : 0,
		name : 'updateCount'
	},
	/*end*/
	{
		fieldLabel : 'Lookup Name',
		maxLength : 45,
		maxWidth : 400,
		name : 'lookupName'
	}, {
		fieldLabel : 'Value',
		maxLength : 255,
		maxWidth : 400,
		name : 'value'
	}, {
		xtype : 'numberfield',
		fieldLabel : 'Value Number',
		hideTrigger : true,
		maxLength : 9,
		maxWidth : 180,
		name : 'valueNumber'
	}, {
		fieldLabel : 'Description',
		maxLength : 255,
		maxWidth : 400,
		name : 'description'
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
	}

	]

});