Ext.define('CapsPay.view.adminview.system.taxstates.TaxStatesForm', {
	extend : 'Ext.form.Panel',
	requires : ['Ext.form.Panel', 'Ext.button.Button', 'CapsPay.view.common.CustomTextField', 'Ext.grid.plugin.RowEditing'],
	xtype : 'system-taxstatesForm',
	bodyPadding : '5 10 5 10',
	
	layout : {
		type : 'vbox'
	},
	dockedItems : [{
		xtype : 'toolbar',
		dock : 'top',
		// enableOverflow : true,
		defaults : {
			xtype : 'button'
		},
		items : [{
			text : 'Clear',
			handler : 'onClearBtnClick',
			reference : 'tbClearBtn'
		}, {
			text : 'Save',
			handler : 'onSaveValidateForm',
			iconCls : 'save-icon',
			reference : 'tbSaveBtn'
		}, {
			text : 'Refresh List',
			iconCls : 'refresh-icon',
			handler : 'onRefreshBtnClick',
			reference : 'refreshBtn'
		}]
	}],
	defaults : {
		labelWidth : 150,
		maxWidth : 1000
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [
	/* hidden field value is used to save the form */
	{
		xtype : 'customtextfield',
		fieldLabel : 'TaxState Id',
		name : 'taxStateId',
		hidden : true,
		width : '50%'
	},
	/* end */
	{
		xtype : 'fieldcontainer',
		layout : {
			type : 'hbox',
			pack : 'start'
		},
		width : '100%',
		defaults : {
			labelWidth : 130
		},
	},{
		xtype : 'checkbox',
		fieldLabel : 'Nondiscretionary',
		inputValue : 1,
		uncheckedValue : 0,
		maxWidth:350,
		maxLength : 10,
		name : 'isNondiscretionary',
		reference:'isNondiscretionary',
		listeners : {
			change : 'onNonDiscretionaryClick'
		}
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Affects MPRule',
		maxWidth:350,
		inputValue : 1,
		uncheckedValue : 0,
		padding : '5 5 0 0',
		maxLength : 10,
		name : 'isAffectsMpRule',
		reference:'isAffectsMpRule',
		bind : {
			disabled : '{!isNondiscretionary.checked}'
		},
		listeners : {
			change : 'onAffectsMPRuleClick'
		}
		
	}, {
		xtype : 'checkbox',
		fieldLabel : 'Affects OTRule',
		maxWidth:350,
		maxLength : 10,
		inputValue : 1,
		uncheckedValue : 0,
		disabled : true, // this change will be modified when the new ticket is created for the OT Rule
		padding : '5 5 0 0',
		name : 'isAffectsOtRule',
		reference:'isAffectsOtRule',
		// bind : {
		// disabled : '{!isNondiscretionary.checked}'
		// },
		// listeners : {
		// 	change : 'onAffectsOtRuleClick'
		// }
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