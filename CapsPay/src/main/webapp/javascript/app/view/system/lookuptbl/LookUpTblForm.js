/**
 * this is the lookup table form of detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.system.lookuptbl.LookUpTblForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'lookuptblform',
	isDuplicateBtn:true,
	autoScroll:true,
	bodyPadding:10,
     defaults:{
    	xtype:'customtextfield',
    	layout:'anchor',
    	allowBlank:false
     },
     items:[
            /*hidden field value is used to save the form*/
			{
				fieldLabel:'IdLookUp',
				maxLength:45,
				anchor:'40%',
				hidden:true,
				allowBlank:true,
				name:'id'
			},
			{
            	fieldLabel:'UpdateCount',
            	hidden:true,
            	value:0,
            	name:'updateCount'
            },
            {
            	fieldLabel:'IsDeleted',
            	hidden:true,
            	value:0,
            	name:'deleted'
            },
            /*end*/
            {
            	fieldLabel:'Lookup Name',
            	maxLength:45,
            	anchor:'40%',
            	name:'lookupName'
            },
            {
            	fieldLabel:'Value',
            	maxLength:255,
            	anchor:'40%',
            	name:'value'
            },
            {
            	xtype:'numberfield',
            	fieldLabel:'Value Number',
            	hideTrigger:true,
            	maxLength:9,
            	anchor:'20%',
            	name:'valueNumber'
            },
            {
            	fieldLabel:'Description',
            	maxLength:255,
            	anchor:'40%',
            	name:'description'
            }
            
            ]
	
});