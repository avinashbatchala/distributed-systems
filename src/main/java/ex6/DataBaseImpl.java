package ex6;

import java.util.HashMap;
import java.util.Map;

public class DataBaseImpl implements DataBase {

    private final HashMap<Integer, String> data = new HashMap<>();

    @Override
    public synchronized String getRecord(int index) {
        return data.get(index);
    }

    @Override
    public synchronized void addRecord(int index, String record) {
        data.put(index, record);
    }

    @Override
    public synchronized int getSize() {
        return data.size();
    }

    @Override
    public synchronized int getIndex(String record) {

        for (Map.Entry<Integer, String> entry : data.entrySet()) {
            if (record.equals(entry.getValue())) {
                return entry.getKey();
            }
        }

        return -1;
    }

    @Override
    public synchronized DBResult getRecordObj(int index) {

        DBResult result = new DBResult();

        result.setKey(index);
        result.setValue(data.get(index));

        return result;
    }
}
