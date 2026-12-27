class ProgramsController < ApplicationController
  def index
    # 聴取済み番組のうち、次の更新回に入ったものを自動で未聴取に戻す
    Program.reset_stale_listened!

    @program = Program.new
    # Step 4: 次回更新日が近い順にソート
    @unlistened_programs = Program.where(listened: [false, nil]).sort_by { |p| p.next_update_date || Date.new(9999, 12, 31) }
    @listened_programs = Program.where(listened: true).sort_by { |p| p.next_update_date || Date.new(9999, 12, 31) }
  end

  def list
    @programs = Program.order(:name)
  end

  def create
    @program = Program.new(program_params)
    @program.listened = false

    if @program.save
      redirect_to root_path
    else
      render :index
    end
  end

  def edit
    @program = Program.find(params[:id])
  end

  def update
    @program = Program.find(params[:id])

    if @program.update(program_params)
      redirect_to programs_path
    else
      render :edit
    end
  end

  def destroy
    @program = Program.find(params[:id])
    @program.destroy
    # 削除した番組の編集画面へ戻ると404になるため、常に番組一覧へ移る
    redirect_to list_programs_path, status: :see_other
  end

  def toggle
    program = Program.find(params[:id])
    if program.listened
      program.update(listened: false)
    else
      program.mark_as_listened!
    end
    redirect_back fallback_location: root_path
  end

  private

  def program_params
    params.require(:program).permit(:name, :frequency_type, :weekday, :week_of_month, :base_date)
  end
end
