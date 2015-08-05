/**
 * This is W/c Mapping form
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.wcmapping.WcMappingForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'system-wcmappingform',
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
	       {
   			xtype : 'container',
   			layout : 'hbox',
   			padding : '5 5 0 0',
//   			anchor : '80%',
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