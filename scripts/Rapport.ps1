# Rapport d'etat de la messagerie MediLog
$sortie = "C:\Projet\rapport.txt"
$lignes = foreach ($db in Get-MailboxDatabase -Status) {
  $copies = Get-MailboxDatabaseCopyStatus -Identity $db.Name
  [pscustomobject]@{
    Base         = $db.Name
    ServeurActif = $(if ($db.MountedOnServer) { $db.MountedOnServer } else { $db.Server.Name })
    Etat         = $(if ($db.Mounted) { "Montee" } else { "Demontee" })
    Taille       = $db.DatabaseSize
    NbBoites     = @(Get-Mailbox -Database $db.Name -ResultSize Unlimited).Count
    Copies       = ($copies | ForEach-Object { "$($_.MailboxServer):$($_.Status)" }) -join " | "
  }
}
"Rapport messagerie MediLog - $(Get-Date -Format 'dd/MM/yyyy HH:mm')" | Out-File $sortie
$lignes | Format-Table -AutoSize | Out-String -Width 250 | Out-File $sortie -Append