/**
 * This is W/c Mapping form
 * @author svangara
 */

Ext.define('CapsPay.view.system.workstatus.WorkStatusForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'workstatusform',
	isDuplicateBtn:false,
	autoScroll:true,
	bodyPadding:10,
	defaults:{
		xtype:'customtextfield',
		layout:'anchor',
		labelWidth:150
	},
	fieldDefaults: {
        msgTarget: 'side',
        anchor:'100%',
//        labelStyle: 'font-weight:bold'
    },
	items:[
	       {
			fieldLabel:'idworkStatus',
			anchor:'40%',
			maxLength:15,
			hidden:true,
			name:'idworkStatus'
		   },
	       {
			fieldLabel:'Status shown in list',
			anchor:'30%',
			name:'workStatusDesc'
	       },
	       {
	    	   xtype:'combobox',
	    	   fieldLabel:'Internal Status Code',
	    	   anchor:'35%',
	    	   maxLength:15,
	    	   name:'workStatus'
	       },
	       {
	    	   fieldLabel:'Sort Order',
	    	   anchor:'20%',
	    	   maxLength:4,
	    	   name:'workStatusOrder'
	       }
	       ]
});