/**
 * This is W/c Mapping form
 * @author svangara
 */

Ext.define('CapsPay.view.system.wcmapping.WcMappingForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'wcmappingform',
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
			fieldLabel:'idaxWorkCompMapping',
			anchor:'40%',
			maxLength:15,
			hidden:true,
			name:'idaxWorkCompMapping'
		   },
	       {
			   xtype : 'combo',
				fieldLabel : 'State',
				bind : {
					store : '{stateList}'
				},
				valueField : 'id',
				displayField : 'state',
				queryMode : 'local',
				anchor : '25%',
				name : 'state',
				allowBlank:false
	       },
	       {
	    	   fieldLabel:'Am Wcomp Code',
	    	   anchor:'35%',
	    	   maxLength:15,
	    	   name:'amWcompCode'
	       },
	       
	       ]
});