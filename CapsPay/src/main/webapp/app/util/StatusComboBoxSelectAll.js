Ext.define('CapsPay.util.StatusComboBoxSelectAll', {
	alias: 'plugin.statusComboBoxSelectAll',
    init: function (combo) {
        combo.on({
            select: function (me, records) {
                var len = records.length,
                    store = combo.getStore(),
                    diff = records.length != store.count,
                    newAll = false,
                    all = false,
                    newRecords = [];
                
                // toggle all selections
                Ext.each(records, function (obj, i, recordsItself) {
                    if (records[i].data.statusId === 'All') {
                        allRecord = records[i];
                        if (!combo.allSelected) {
                            len = store.getCount();
                            combo.select(store.getRange());
                            combo.allSelected = true;
                            all = true;
                            newAll = true;
                        } else {
                            all = true;
                        }
                    } else if (diff && !newAll) {
                        newRecords.push(records[i]);
                    }
                });
                if (combo.allSelected && !all) {
                    combo.clearValue();
                    combo.allSelected = false;
                } else if (diff && !newAll) {
                    combo.select(newRecords);
                    combo.allSelected = false;
                }
            }
        })
    }
});