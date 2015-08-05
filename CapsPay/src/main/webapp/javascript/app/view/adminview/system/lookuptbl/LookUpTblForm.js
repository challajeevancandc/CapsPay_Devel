''/**
 * this is the lookup table form of detail view
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.system.lookuptbl.LookUpTblForm',{
	extend:'CapsPay.view.common.CustomForm',
	requires:['CapsPay.view.common.CustomForm'],
	xtype:'system-lookuptblform',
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
            },
            {
    			xtype : 'container',
    			layout : 'hbox',
    			padding : '5 5 0 0',
//    			anchor : '80%',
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