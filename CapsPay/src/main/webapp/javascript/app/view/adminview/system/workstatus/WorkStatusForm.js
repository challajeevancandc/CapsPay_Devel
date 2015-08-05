/**
 * This is W/c Mapping form
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.system.workstatus.WorkStatusForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'system-workstatusform',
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