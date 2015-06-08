/**
 * This is NonSymTaxLocation form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.system.nonsymmetrytaxloc.NonSymTaxLocForm', {
	extend : 'CapsPay.view.common.CommonForm',
	requires : [ 'CapsPay.view.common.CommonForm' ],
	xtype : 'nonsymtaxlocform',
	isDuplicateBtn : false,
	autoScroll : true,
	bodyPadding : 10,
	defaults : {
//		xtype : 'textfield',
		layout : 'anchor',
		
	},
	items : [ {
		xtype : 'fieldcontainer',
		anchor : '80%',
		layout : 'hbox',
		items : [ {
			xtype:'combobox',
			fieldLabel : 'Non-Symmetry Tax',
			labelWidth : 150,
			 width : '50%',
//			maxLength : 15,
			// hidden:true,
			name : 'description'
		}, {
			xtype:'combobox',
			fieldLabel : 'Location',
			margin:'0 0 0 15px',
			// anchor : '40%',
//			maxLength : 15,
			name : 'locCode'
		}, ]
	},
	{
		xtype:'combobox',
		fieldLabel : 'Location Level',
		labelWidth : 150,
		// anchor : '60%',
//		maxLength : 45,
		name : 'LocationLvl'
	}, ]
});