/**
 * This is Work Zone form
 * @author svangara
 */

Ext.define('CapsPay.view.system.workzones.WorkZoneForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'workzoneform',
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
			fieldLabel:'idworkZone',
			anchor:'40%',
			maxLength:15,
			hidden:true,
			name:'idworkZone'
		   },
	       {
			fieldLabel:'Work Zone shown in list',
			anchor:'30%',
			maxLength:20,
			name:'workZoneDesc'
	       },
	       {
	    	   fieldLabel:'Internal work zone code',
	    	   anchor:'30%',
	    	   maxLength:15,
	    	   name:'workZone'
	       },
	       {
	    	   fieldLabel:'Sort Order',
	    	   anchor:'20%',
	    	   maxLength:4,
	    	   name:'workZoneOrder'
	       }
	       ]
});