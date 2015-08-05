/**
 * This is NonSymTaxLocation form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.nonsymmetrytaxloc.NonSymTaxLocForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'system-nonsymtaxlocform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
//		xtype : 'customtextfield',
		layout : 'anchor',
		
	},
	items : [ {
		xtype : 'fieldcontainer',
		anchor : '100%',
		layout : 'hbox',
		items : [ {
			xtype:'combobox',
			fieldLabel : 'Non-Symmetry Tax',
			labelWidth : 150,
			anchor : '70%',
//			maxLength : 15,
			// hidden:true,
			name : 'description'
		}, {
			xtype : 'combo',
			fieldLabel : 'Location',
			bind : {
				store : '{locationCodeList}'
			},
			valueField : 'id',
			displayField : 'locCode',
			queryMode : 'local',
			anchor : '25%',
			name : 'locCode',
			margin:'0 0 0 15px'
		}, ]
	},
	{
		xtype:'combobox',
		fieldLabel : 'Location Level',
		labelWidth : 150,
		// anchor : '60%',
//		maxLength : 45,
		name : 'locationLvl'
	},
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
//		anchor : '80%',
		items : [ {
			xtype : 'displayfield',
			fieldLabel : 'Last updated By'
		},
		{
			xtype : 'tbspacer',
			width : 5
		}, 
		{
			xtype : 'displayfield',
			name : 'updateUser'
		},
		{
			xtype : 'tbspacer',
			width : 50
		}, 
		{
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
	}
	]
});