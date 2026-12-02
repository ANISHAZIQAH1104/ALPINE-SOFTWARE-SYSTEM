package model;

public class FollowUpRequest extends ServiceRequest {
    private int followUpCount;
    private String followUpReason;

    public FollowUpRequest() {}

    public int getFollowUpCount() { return followUpCount; }
    public void setFollowUpCount(int followUpCount) { this.followUpCount = followUpCount; }

    public String getFollowUpReason() { return followUpReason; }
    public void setFollowUpReason(String followUpReason) { this.followUpReason = followUpReason; }
}