class UsersController < ApplicationController
  before_action :require_admin
  def index = @users = User.order(:name)
  def new = @user = User.new
  def create
    @user = User.new(params.require(:user).permit(:name, :email, :password, :password_confirmation, :role))
    if @user.save
      redirect_to users_path, notice: "User created"
    else
      render :new, status: :unprocessable_entity
    end
  end
end
