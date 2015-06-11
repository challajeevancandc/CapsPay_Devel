/**
 * This is W/c Mapping form
 * @author svangara
 */

Ext.define('CapsPay.view.system.wcmapping.WcMappingForm',{
	extend:'CapsPay.view.common.CommonForm',
	requires:['CapsPay.view.common.CommonForm'],
	xtype:'wcmappingform',
	isDuplicateBtn:false,
	autoScroll:true,
	bodyPadding:10,
	defaults:{
		xtype:'textfield',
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
			fieldLabel:'idaxWorkCompMapping',
			anchor:'40%',
			maxLength:15,
			hidden:true,
			name:'idaxWorkCompMapping'
		   },
	       {
			xtype:'combobox',
			fieldLabel:'State',
			anchor:'25%',
			name:'state'
	       },
	       {
	    	   fieldLabel:'Am Wcomp Code',
	    	   anchor:'35%',
	    	   maxLength:15,
	    	   name:'amWcompCode'
	       },
	       
	       ]
});