/**
 * This is W/c Type form
 * @author svangara
 */

Ext.define('CapsPay.view.system.wctypes.WcTypeForm',{
	extend:'CapsPay.view.common.CommonForm',
	requires:['CapsPay.view.common.CommonForm'],
	xtype:'wctypeform',
	isDuplicateBtn:false,
	autoScroll:true,
	bodyPadding:10,
	defaults:{
		xtype:'customtextfield',
		layout:'anchor',
		labelWidth:130
	},
	fieldDefaults: {
        msgTarget: 'side',
        anchor:'100%',
//        labelStyle: 'font-weight:bold'
    },
	items:[
	       {
			fieldLabel:'idaxWorkCompDef',
			anchor:'40%',
			maxLength:15,
			hidden:true,
			name:'idaxWorkCompDef'
		   },
	       {
			fieldLabel:'Work Comp Type',
			anchor:'35%',
			maxLength:20,
			name:'printerName'
	       },
	       {
	    	   xtype:'customtextarea',
	    	   fieldLabel:'Description',
	    	   anchor:'55%',
//	    	   maxLength:45,
	    	   name:'description'
	       },
	       
	       ]
});