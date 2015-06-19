/**
 * This view/class is used to provide grid with combo view.
 * if you need customized grid with combo then define class by extending  this class
 * @author kshahu
 */

Ext.define('CapsPay.view.common.CustomComboGrid',{
	extend:'Ext.grid.Panel',
	xtype:'customcombogrid',
	comboText:'Contract Name',
	gridComboFilterEnabled:true,
	//gridSearchEnabled:false,
	gridMode:'local',
	comboStoreName:'{Dummy}',
	comboWidth:'50%',
	comboEmptyText:'Select...',
	valueField:'id',
	displayField:'value',
	//minChars:2,
	searchTbPos:'top',
	initComponent:function(){
		var me=this;
		me.callParent();
		 if(me.gridComboFilterEnabled){
			var tb = ('bottom' === me.searchTbPos) ? me.getDockedItems('toolbar[dock="bottom"]') : me.getDockedItems('toolbar[dock="top"]');
		    if(tb.length > 0)
				tb = tb[0];
			else {
				tb = Ext.create('Ext.toolbar.Toolbar', {dock: me.searchTbPos});
				me.addDocked(tb);
			}
			tb.add({
				 xtype:'combo',
				 reference:'gridComboItemId',
				 valueField:me.valueField,
				 displayField:me.displayField,
				 fieldLabel:me.comboText,
				 width:me.comboWidth,
				 emptyText:me.comboEmptyText,
				 triggerAction:'all', 
				 queryMode:'local',
				 bind:{
					 store:me.comboStoreName
				 },
				 listeners:{
					 select:me.onComboSelectionChange,
					 change:me.onComboSearch
				 }
			});
		}
		 
	},
	onComboSearch:function(cmb, newValue, oldValue, eOpts){
		
	},
    onComboSelectionChange:function(cmb,rec,eOpts){
    	if(!cmb.isValid()) {
			return;
		}
	    	/*//Searching the save button
		 	var saveBtn=Ext.ComponentQuery.query('button[text="Save"]',cmb.up('tabpanel').getActiveTab())[0];
		 	if(saveBtn){
				//enabling save button
				 saveBtn.setDisabled(false);
			}*/
			var val = cmb.getValue(),
			cmbgrid=cmb.up('tabpanel').getActiveTab().down('customcombogrid'), //get common grid object
			store = cmbgrid.getStore(),
			proxy = store.getProxy();
			
 
		// grid's store filter
		if('local' === cmbgrid.gridMode) {
			store.clearFilter();
			/*if(val) {
				store.filterBy(function(r) {
					var retval = false;
					this.menu.items.each(function(item) {
						if(!item.checked || retval) {
							return;
						}
						var rv = r.get(item.dataIndex);
						rv = rv instanceof Date ? Ext.Date.format(rv, this.dateFormat || r.fields.get(item.dataIndex).dateFormat) : rv;
						var re = new RegExp(val, 'gi');
						retval = re.test(rv);
					}, this);
					if(retval) {
						return true;
					}
					return retval;
				}, this);
			}
			else {
			}*/
		}
		// ask server to filter records
		// your proxy must be a Server proxy
		else if(proxy instanceof Ext.data.proxy.Server) {
			// delete existing params and add new extra params to store
			delete(proxy.extraParams[cmb.valueField]);
			if (store.lastOptions && store.lastOptions.params) {
				delete(proxy.lastOptions.params[cmb.valueField]);
			}
			if(val!='' && val!=undefined) {
				proxy.extraParams[cmb.valueField] = val;
			}
 
			// reload store
			store.load();
		}

		
	}
	
});