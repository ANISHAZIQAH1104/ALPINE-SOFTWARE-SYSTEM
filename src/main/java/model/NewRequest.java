package model;

public class NewRequest extends ServiceRequest {
    private String priorityLevel;
    private String preferredCompletionDate;

    public NewRequest() {}

    public String getPriorityLevel() { return priorityLevel; }
    public void setPriorityLevel(String priorityLevel) { this.priorityLevel = priorityLevel; }

    public String getPreferredCompletionDate() { return preferredCompletionDate; }
    public void setPreferredCompletionDate(String preferredCompletionDate) { this.preferredCompletionDate = preferredCompletionDate; }
}