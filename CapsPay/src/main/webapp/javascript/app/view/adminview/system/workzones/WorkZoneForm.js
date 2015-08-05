/**
 * This is Work Zone form
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workzones.WorkZoneForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'system-workzoneform',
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