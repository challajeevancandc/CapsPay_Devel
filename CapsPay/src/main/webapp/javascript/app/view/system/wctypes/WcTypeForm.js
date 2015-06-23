/**
 * This is W/c Type form
 * @author svangara
 */

Ext.define('CapsPay.view.system.wctypes.WcTypeForm',{
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'wctypeform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor',
		labelWidth : 130
	},
	fieldDefaults : {
		msgTarget : 'side',
		anchor : '100%',
	//        labelStyle: 'font-weight:bold'
	},
	items : [ {
		fieldLabel : 'idaxWorkCompDef',
		anchor : '40%',
		maxLength : 15,
		hidden : true,
		name : 'id'
	}, {
		fieldLabel : 'UpdateCount',
		hidden : true,
		value : 0,
		name : 'updateCount'
	}, {
		fieldLabel : 'IsDeleted',
		hidden : true,
		value : 0,
		name : 'deleted'
	}, {
		fieldLabel : 'ContractType',
		anchor : '40%',
		//				maxLength:15,
		hidden : true,
		reference : 'relatedContractType',
		name : 'contractType'
	}, {
		fieldLabel : 'Work Comp Type',
		anchor : '35%',
		maxLength : 20,
		name : 'workCompType'
	}, {
		xtype : 'customtextarea',
		fieldLabel : 'Description',
		anchor : '55%',
		//	    	   maxLength:45,
		name : 'description'
	}, {
		xtype : 'fieldcontainer',
		layout : 'hbox',
		anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By',
			name : 'updateUser'
		}, {
			xtype : 'tbspacer',
			width : '2%'
		}, {
			xtype : 'label',
			text : ' @ '
		}, {
			xtype : 'tbspacer',
			width : '2%'
		}, {
			xtype : 'displayfield',
			fieldLabel : '',
			name : 'updateDatetime'
		} ]
	}

	]
});